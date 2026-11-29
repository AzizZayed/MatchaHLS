#include <stdio.h>

// Regression test for the loop-free "return-only switch" hoisting path
// (processReturnSwitch): a whole-function dispatch-by-match kernel, like
// the benchmark/micro family's own run_micro, has no enclosing loop at
// all, so the ordinary loop-based sink-hoist detection never finds it.
// Covers: a bare-return named case, a named case with a setup statement
// before its return (falls out of the general per-statement interpreter
// for free), and a reducible wildcard.
sumtype Op {
  M0 { int a; },
  M1 { int a; },
  M2 { int a; },
};

int run_micro(Op op) {
  match (op) {
    case M0 { a } => return a * 1;
    case M1 { a } => { int t = a * 2; return t + 1; }
    case _ => return -1;
  }
}

int main() {
  printf("%d\n", run_micro(M0{.a = 3}));
  printf("%d\n", run_micro(M1{.a = 5}));
  printf("%d\n", run_micro(M2{.a = 99}));
  return 0;
}
