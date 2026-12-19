<img src="docs/logo/nili.svg" alt="Nili's logo, a blue seal" width="220">

# Nili

Nili is a small, statically typed language that compiles to native code through LLVM. It is memory safe without
a garbage collector and without lifetimes, because **a reference only lives for the call it is passed to**.

```
struct Account { owner: String, balance: int }

impl Account {
    func deposit(mut self, amount: int) { self.balance += amount; }
}

func describe(a: &Account) {
    print(a.owner, "has", a.balance);
}

func main() {
    mut a = Account { owner: String.from("tuna"), balance: 0 };
    a.deposit(50);
    describe(&a);
}
```

The rest of the design follows from that one rule:

- **Single owners.** Every value that owns memory has one owner. Passing it moves it, and the owner frees it.
- **References.** A reference is only an argument, so there is nothing to annotate and the borrow checker looks
  at one call at a time.
- **ikwid.** Calling C and reading raw memory need an explicit `ikwid { }`, short for "I know what I'm doing".
  Every unchecked line in a program is easy to find.
- **Errors.** Most errors come with a `help:` line that says how to fix them.
- **Kernels.** `nili build --freestanding` makes an object with no libc for x86_64, aarch64 or riscv64.
  `String`, `Vec` and `Map` still work there. Raw pointers, bit operators, packed structs, aligned variables,
  inline assembly and `extern func` entry points are there for the code that talks to hardware.

[The Nili book](docs/book/README.md) teaches the language step by step, [docs/why.md](docs/why.md) explains the
ideas, and [docs/language.md](docs/language.md) is the full language.

## Install

Download the archive for your system from the [releases](https://github.com/nili-lang/nili/releases) and put
`nili` on your `PATH`. Building a program also needs a C compiler, which links the result:

| system | archive | C compiler |
|---|---|---|
| Linux | `nili-vX-linux-x86_64.tar.gz` | `cc`, from gcc or clang |
| macOS | `nili-vX-macos-arm64.tar.gz` | `cc`, from `xcode-select --install` |
| Windows | `nili-vX-windows-x86_64.zip` | `clang` of an [MSYS2](https://www.msys2.org) CLANG64 shell: `pacman -S mingw-w64-clang-x86_64-clang` |

```
nili build hello.nili -o hello
./hello
```

`nili run hello.nili` does both in one step and cleans up after.

On Windows the program gets `.exe` at the end of its name. It only needs Windows itself to run, reads its
arguments and file names as UTF-8, and writes its output byte for byte, with `\n` and not `\r\n`.

## Build from source

You need clang and LLVM 23: from your package manager on Linux, `brew install llvm` on macOS, and on Windows
`pacman -S make mingw-w64-clang-x86_64-clang mingw-w64-clang-x86_64-lld mingw-w64-clang-x86_64-llvm` in an MSYS2
CLANG64 shell.

```
make            # build/nili
make test       # what the compiler says about small files, programs that run, the book, and nili building itself
```

The compiler is written in Nili, so it takes a Nili to build it. The first `make` downloads a released one, which
[boot.sh](boot.sh) names together with its checksum. To use your own, pass `make NILI=/path/to/nili`.

On macOS, pass Homebrew's llvm-config: `make LLVM_CONFIG=$(brew --prefix llvm)/bin/llvm-config`.

There is no release for other systems, like Linux on ARM. The v0.3.0 tag is the last one with a compiler in C next
to the Nili one, and it needs only clang and LLVM: build Nili there once, then build newer ones with it.

## Status

The compiler is written in Nili and builds itself: a released Nili builds a first compiler from the sources, and
that one builds `build/nili`. `make test` checks that `build/nili` builds exactly the same program again. LLVM makes
the machine code, and the runtime that goes into every program is Nili too, on top of the C library of the system.
