#include <stdio.h>

// Negative case for processReturnSwitch: a return reached via a nested
// if/else branch is NOT modeled (CaseInterpreter::ReturnHoistMode is
// deliberately disabled while interpreting an if/else's branches, so
// this is rejected rather than silently ignoring whichever branch
// wasn't taken) -- the whole switch must stay untouched, still correct.
sumtype Op {
  M0 { int a; },
  M1 { int a; },
};

int run_micro(Op op) {
  match (op) {
    case M0 { a } => return a * 1;
    case M1 { a } => { if (a > 0) return a; else return -a; }
  }
}

int main() {
  int r0 = run_micro(M0{.a = 3});
  int r1 = run_micro(M1{.a = -5});
  printf("%d %d\n", r0, r1);
  return (r0 == 3 && r1 == 5) ? 0 : 1;
}
