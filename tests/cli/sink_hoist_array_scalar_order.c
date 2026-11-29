#include <stdio.h>

/* Regression fixture mirroring calc.mt's own real shape exactly (found by
   reading and running the ORIGINAL Python optimizer.py's render()):
   an array sink indexed by a SCALAR sink that is ALSO committed in the
   same switch ('stack[sp] = ...; sp = sp + 1;', matching calc's Push
   case). The array's index is evaluated inline at COMMIT time, not
   pre-computed as a candidate, so array commits must run BEFORE scalar
   commits -- otherwise this array write would see sp's already-
   incremented value instead of the original one, writing to the wrong
   slot. */
sumtype Op {
    Push { int val; },
    Nop,
};

int run(Op *prog, int n) {
    int stack[4] = { 0, 0, 0, 0 };
    int sp = 0;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case Push { val } => {
                stack[sp] = val;
                sp = sp + 1;
            }
            case Nop => sp = sp;
        }
    }
    return stack[0];
}

int main(void) {
    Op prog[1];
    prog[0] = Push{ .val = 99 };
    printf("%d\n", run(prog, 1));
    return 0;
}
