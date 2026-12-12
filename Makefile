
CC = clang
CFLAGS = -std=c11 -Wall -Wextra -Werror
INCLUDES = -Iinclude
LLVM_CONFIG = llvm-config
# linux, macos, or windows in an msys2 clang64 shell
WINDOWS = $(filter Windows_NT,$(OS))
MACOS = $(filter Darwin,$(shell uname -s))
EXE = $(if $(WINDOWS),.exe)
# make LLVM_LINK=--link-static gives a compiler that runs without libLLVM installed.
# --as-needed (-dead_strip_dylibs on macos) drops system libs llvm lists but never uses, like z3. windows links everything in, so nili.exe
# only needs windows itself. llvm is c++, macos and msys2 use libc++
LLVM_LINK =
LLVM_CFLAGS = $(shell $(LLVM_CONFIG) --cflags)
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
# on windows the compiler gets the stack linux gives it, and the manifest that makes it use utf-8
WINDRES = windres
WIN_RES = $(if $(WINDOWS),build/nili.res.o)
WIN_STACK = -Wl,--stack,8388608
WIN_FLAGS = $(if $(WINDOWS),$(WIN_STACK) $(WIN_RES))

LEXER_SRC = \
	src/lexer/token.c \
	src/lexer/lexer.c

PARSER_SRC = \
	src/parser/ast.c \
	src/parser/parser.c

SEMA_SRC = \
	src/sema/type.c \
	src/sema/sema.c

IR_SRC = \
	src/ir/ir.c \
	src/ir/lower.c

SRC = \
	src/main.c \
	src/platform.c \
	$(LEXER_SRC) \
	$(PARSER_SRC) \
	$(SEMA_SRC) \
	$(IR_SRC) \
	$(CODEGEN_SRC)

CODEGEN_SRC = \
	src/codegen/codegen.c

RUNTIME_INC = build/runtime.inc
CORE_INC = build/core.inc

# the compiler is written in nili. the c one is only the seed that builds it the first time
BOOT = build/nili-boot$(EXE)
TARGET = build/nili$(EXE)
# the runtime nili writes next to each program it builds, and the core of a freestanding build, as nili strings
RUNTIME_TEXT = src/codegen/runtime_text.nili
NILI_SRC = $(shell find src -name '*.nili') $(RUNTIME_TEXT)
# nili drives llvm through its c api. on windows it also gets the manifest that makes it use utf-8
NILI_LIBS = $(LLVM_LIBS) $(WIN_RES)
TEST_LEXER = build/test_lexer$(EXE)
TEST_PARSER = build/test_parser$(EXE)
TEST_SEMA = build/test_sema$(EXE)
TEST_IR = build/test_ir$(EXE)

all: $(TARGET)

$(BOOT): $(SRC) $(RUNTIME_INC) $(CORE_INC) $(WIN_RES)
	mkdir -p build
	$(CC) $(CFLAGS) $(INCLUDES) -Ibuild $(LLVM_CFLAGS) $(SRC) $(LLVM_LIBS) $(WIN_FLAGS) -o $(BOOT)

$(TARGET): $(BOOT) $(NILI_SRC) $(WIN_RES)
	./$(BOOT) build src/main.nili -o $(TARGET) $(NILI_LIBS)

build/nili.res.o: win/nili.rc win/nili.manifest
	mkdir -p build
	$(WINDRES) --include-dir win win/nili.rc -O coff -o build/nili.res.o

# the runtime source is baked into the compiler as one c string
$(RUNTIME_INC): runtime/runtime.c
	mkdir -p build
	awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); print "\"" $$0 "\\n\"" }' runtime/runtime.c > $(RUNTIME_INC)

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

$(CORE_INC): runtime/core.nili
	mkdir -p build
	awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); print "\"" $$0 "\\n\"" }' runtime/core.nili > $(CORE_INC)

# the c unit tests and stage1.sh keep the seed in step with nili, the rest tests nili
test: $(BOOT) $(TARGET) $(TEST_LEXER) $(TEST_PARSER) $(TEST_SEMA) $(TEST_IR)
	./$(TEST_LEXER)
	./$(TEST_PARSER)
	./$(TEST_SEMA)
	./$(TEST_IR)
	sh tests/stage1.sh $(BOOT) $(TARGET)
	sh tests/run.sh $(TARGET)
	sh tests/errors.sh $(TARGET)
	sh tests/book.sh $(TARGET)
	NM=$(LLVM_BIN)/llvm-nm READELF=$(LLVM_BIN)/llvm-readelf sh tests/freestanding.sh $(TARGET)
	STRIP=$(LLVM_BIN)/llvm-strip sh tests/bootstrap.sh $(TARGET) $(NILI_LIBS)

$(TEST_LEXER): tests/lexer/test_lexer.c $(LEXER_SRC)
	mkdir -p build
	$(CC) $(CFLAGS) $(INCLUDES) tests/lexer/test_lexer.c $(LEXER_SRC) -o $(TEST_LEXER)

$(TEST_PARSER): tests/parser/test_parser.c $(LEXER_SRC) $(PARSER_SRC)
	mkdir -p build
	$(CC) $(CFLAGS) $(INCLUDES) tests/parser/test_parser.c $(LEXER_SRC) $(PARSER_SRC) -o $(TEST_PARSER)

$(TEST_SEMA): tests/sema/test_sema.c $(LEXER_SRC) $(PARSER_SRC) $(SEMA_SRC)
	mkdir -p build
	$(CC) $(CFLAGS) $(INCLUDES) tests/sema/test_sema.c $(LEXER_SRC) $(PARSER_SRC) $(SEMA_SRC) -o $(TEST_SEMA)

$(TEST_IR): tests/ir/test_ir.c $(LEXER_SRC) $(PARSER_SRC) $(SEMA_SRC) $(IR_SRC)
	mkdir -p build
	$(CC) $(CFLAGS) $(INCLUDES) tests/ir/test_ir.c $(LEXER_SRC) $(PARSER_SRC) $(SEMA_SRC) $(IR_SRC) -o $(TEST_IR)

clean:
	rm -f $(BOOT) $(TARGET) $(RUNTIME_INC) $(CORE_INC) $(RUNTIME_TEXT) $(WIN_RES) $(TEST_LEXER) $(TEST_PARSER) $(TEST_SEMA) $(TEST_IR)

.PHONY: all test clean
