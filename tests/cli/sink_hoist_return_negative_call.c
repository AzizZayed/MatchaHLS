#include <stdio.h>

// Negative case for processReturnSwitch: a case containing anything the
// symbolic interpreter can't model (here, an ordinary printf call) must
// leave the WHOLE switch untouched -- there's no residual fallback for a
// return-only switch, since it has no enclosing loop body to hold one.
sumtype Op {
  M0 { int a; },
  M1 { int a; },
};

int run_micro(Op op) {
  match (op) {
    case M0 { a } => return a * 1;
    case M1 { a } => { printf("side effect\n"); return a * 2; }
  }
}

int main() {
  int r0 = run_micro(M0{.a = 3});
  int r1 = run_micro(M1{.a = 5});
  printf("%d %d\n", r0, r1);
  return (r0 == 3 && r1 == 10) ? 0 : 1;
}
