
LLVM_CONFIG = llvm-config
# linux, macos, or windows in an msys2 clang64 shell
WINDOWS = $(filter Windows_NT,$(OS))
MACOS = $(filter Darwin,$(shell uname -s))
EXE = $(if $(WINDOWS),.exe)
# make LLVM_LINK=--link-static gives a compiler that runs without libLLVM installed.
# --as-needed (-dead_strip_dylibs on macos) drops system libs llvm lists but never uses, like z3. windows links everything in, so nili.exe
# only needs windows itself. llvm is c++, macos and msys2 use libc++
LLVM_LINK =
AS_NEEDED = -Wl,--as-needed
DEAD_STRIP = -Wl,-dead_strip_dylibs
STATIC_FLAGS = $(if $(MACOS),$(DEAD_STRIP),$(if $(WINDOWS),-static,$(AS_NEEDED)))
CXX_LIB = $(if $(MACOS)$(WINDOWS),-lc++,-lstdc++)
# msys2's llvm-config names import libraries like -lzstd.dll, which would keep the dll even with -static.
# macos has no -static, a release passes ZSTD=/path/to/libzstd.a so it does not need homebrew
ZSTD = -lzstd
LLVM_LIBS = $(if $(LLVM_LINK),$(STATIC_FLAGS)) \
	$(patsubst -lzstd,$(ZSTD),$(patsubst -l%.dll,-l%,$(shell $(LLVM_CONFIG) $(LLVM_LINK) --ldflags --system-libs --libs core target native passes analysis x86 aarch64 riscv))) \
	$(if $(LLVM_LINK),$(CXX_LIB))
LLVM_BIN = $(shell $(LLVM_CONFIG) --bindir)
# on windows the compiler gets the manifest that makes it use utf-8
WINDRES = windres
WIN_RES = $(if $(WINDOWS),build/nili.res.o)

# the compiler is written in nili, so a nili that already runs builds it. boot.sh fetches a released one, or
# make NILI=/path/to/nili uses another. that one builds stage1, and stage1 builds build/nili
NILI = build/boot/nili$(EXE)
STAGE1 = build/nili-stage1$(EXE)
TARGET = build/nili$(EXE)
# the runtime nili writes next to each program it builds, and the core of a freestanding build, as nili strings
RUNTIME_TEXT = src/codegen/runtime_text.nili
NILI_SRC = $(shell find src -name '*.nili') $(RUNTIME_TEXT)
# nili drives llvm through its c api
NILI_LIBS = $(LLVM_LIBS) $(WIN_RES)

all: $(TARGET)

build/boot/nili$(EXE): boot.sh
	sh boot.sh
	touch $@

$(STAGE1): $(NILI) $(NILI_SRC) $(WIN_RES)
	$(NILI) build src/main.nili -o $(STAGE1) -O0 $(NILI_LIBS)

$(TARGET): $(STAGE1)
	./$(STAGE1) build src/main.nili -o $(TARGET) $(NILI_LIBS)

build/nili.res.o: win/nili.rc win/nili.manifest
	mkdir -p build
	$(WINDRES) --include-dir win win/nili.rc -O coff -o build/nili.res.o

STD_SRC = $(sort $(wildcard std/*.nili))

$(RUNTIME_TEXT): runtime/runtime.c runtime/core.nili runtime/std_text.sh $(STD_SRC)
	{ echo '// made by make from runtime/ and std/, edit those instead'; \
	  printf 'pub RUNTIME_C = "'; \
	  awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); printf "%s\\n", $$0 }' runtime/runtime.c; \
	  echo '";'; \
	  printf 'pub CORE = "'; \
	  awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); printf "%s\\n", $$0 }' runtime/core.nili; \
	  echo '";'; \
	  sh runtime/std_text.sh $(STD_SRC); } > $(RUNTIME_TEXT)

test: $(TARGET)
	sh tests/golden.sh $(TARGET)
	sh tests/run.sh $(TARGET)
	sh tests/errors.sh $(TARGET)
	sh tests/book.sh $(TARGET)
	NM=$(LLVM_BIN)/llvm-nm READELF=$(LLVM_BIN)/llvm-readelf sh tests/freestanding.sh $(TARGET)
	STRIP=$(LLVM_BIN)/llvm-strip sh tests/bootstrap.sh $(TARGET) $(NILI_LIBS)

# build/boot stays, so a build after this needs no network
clean:
	rm -f $(STAGE1) $(TARGET) $(RUNTIME_TEXT) $(WIN_RES)

.PHONY: all test clean
