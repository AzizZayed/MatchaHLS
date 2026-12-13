# MatchaHLS

MatchaHLS brings sum types and pattern matching to existing C/C++ high-level
synthesis toolchains. This repository contains `matchapp`, its source-to-source
compiler, and the benchmarks from the paper:

> Abd-El-Aziz Zayed, Paul Teng, and Christophe Dubach.
> "MatchaHLS: Bringing Pattern Matching to Existing High-Level Synthesis Toolchains."
> Design, Automation and Test in Europe Conference (DATE), 2027.

## matchapp

A source-to-source syntax-sugar transpiler that extends C and C++ with real
`sumtype`/`match` keywords (sum types and pattern matching), built as a
small, isolated patch against a pinned Clang release. The forked
Clang is used purely as a parser/front-end; its own CodeGen is never
invoked — `matchapp` desugars `sumtype`/`match` back into plain, portable
C/C++ text that any unmodified compiler (gcc, clang, MSVC, Intel HLS
Compiler, Xilinx/AMD Vitis HLS) can build.

## Layout

- `fork-patch/matchapp.patch` — the entire fork as a single patch against
  upstream LLVM/Clang. **This, not a full checkout, is what's backed up
  here** — `llvm-project` is a ~1.7GB checkout and is reproducible any time
  from the pinned tag below, so committing it wholesale isn't worthwhile.
- `tests/` — a small pass/fail sanity suite (not the formal Clang `lit`
  test suite yet). Two runners, both needing the fork built first (see
  below):
  - `tests/run.sh` exercises the `clang` fork binary directly (`-Xclang
    -fsumtype-sugar ...`); defaults to
    `~/matchapp-build/llvm-project/build/bin/clang`, overridable via
    `MATCHAPP_CLANG`.
  - `tests/run_cli.sh` exercises the `matchapp` CLI binary itself
    (argument handling, language auto-detection, `--lang` override), and
    pipes its output through a real `gcc`/`g++`; defaults to
    `~/matchapp-build/llvm-project/build/bin/matchapp`, overridable via
    `MATCHAPP_BIN`.
- `examples/` — a couple of minimal example programs.
- `bench/` — real `.mt` sources for several HLS benchmark families
  (`calc`, `cpu`, `ledger`, `packet_filter`, `turtle`, `chstone_mips`,
  `micro`, `micro2`), each with `intel`/`vitis` toolchain-specific
  variants and a `generate.sh` to regenerate matchapp's own output;
  `bench/clean.sh` removes all of it.

## Reproducing the fork

The fork is pinned to LLVM/Clang release `llvmorg-19.1.7`. To reproduce the
build this patch was developed and tested against:

```sh
mkdir -p ~/matchapp-build && cd ~/matchapp-build
git clone --filter=blob:none https://github.com/llvm/llvm-project.git
cd llvm-project
git sparse-checkout set --cone llvm clang cmake third-party runtimes
git checkout llvmorg-19.1.7
git apply /path/to/matchapp/fork-patch/matchapp.patch

mkdir build && cd build
cmake -G Ninja ../llvm \
  -DCMAKE_BUILD_TYPE=Debug \
  -DLLVM_ENABLE_PROJECTS=clang \
  -DLLVM_TARGETS_TO_BUILD=Native \
  -DLLVM_ENABLE_ASSERTIONS=ON
ninja clang matchapp
```

This produces two binaries under `build/bin/`:

- `clang` — the forked compiler itself, for debugging/inspecting the
  desugaring directly (e.g. `clang -Xclang -fsumtype-sugar -Xclang
  -ast-print -fsyntax-only file.c`).
- `matchapp` — the actual transpiler CLI: `matchapp file.c -o out.c` writes
  plain, portable C with only the `sumtype`/`match` spans rewritten,
  everything else in the file untouched byte-for-byte.

## Quick example

```c
#include <stdio.h>

sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

double area(Shape s) {
    match (s) {
        case Circle { radius } => return 3.14159 * radius * radius;
        case Square { side } => return side * side;
    }
}

int main(void) {
    printf("%.2f\n", area(Circle{ .radius = 2.0 }));
    printf("%.2f\n", area(Square{ .side = 3.0 }));
    return 0;
}
```

Save this as `shape.c`, then transpile and build it with the `matchapp`
binary from the reproduction steps above, and any unmodified `gcc`/`clang`:

```sh
matchapp shape.c -o shape_out.c
gcc shape_out.c -o shape_out
./shape_out
# 12.57
# 9.00
```

## Citing MatchaHLS

If you use MatchaHLS, please consider citing the relevant publication:

```bibtex
@inproceedings{zayed2027matchahls,
    author = {Zayed, Abd-El-Aziz and Teng, Paul and Dubach, Christophe},
    title = {MatchaHLS: Bringing Pattern Matching to Existing High-Level Synthesis Toolchains},
    year = {2027},
    booktitle = {Design, Automation and Test in Europe Conference (DATE)},
    keywords = {High-Level Synthesis, Pattern Matching, Sum Types, FPGA},
    series = {DATE '27},
    note = {To appear}
}
```

The exact version of the compiler and benchmarks used in the paper is archived
on Zenodo: https://doi.org/10.5281/zenodo.25139072

## License

MatchaHLS is licensed under the Apache License v2.0 with LLVM Exceptions,
the same license as LLVM/Clang. See [LICENSE](LICENSE).
The CHStone-derived `bench/chstone_mips` code keeps its original copyright notice.
