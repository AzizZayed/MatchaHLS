#include <stdio.h>

/* A write to a function-PARAMETER array is never treated as a hoistable
   sink at all, regardless of anything else about the case. 'mem' here
   mirrors cpu_offchip.mt's own real shape: a raw pointer parameter
   written directly from inside a case, with no local copy at all. */
sumtype Op {
    Store { int idx, val; },
    Local { int idx, val; },
};

int scratch[4];

void run(Op *prog, int n, int *mem) {
    for (int i = 0; i < n; i++) {
        Op op = prog[i];
        match (op) {
            case Store { idx, val } => mem[idx] = val;
            case Local { idx, val } => scratch[idx] = val;
        }
    }
}

int main(void) {
    int mem[4] = { 0, 0, 0, 0 };
    Op prog[2];
    prog[0] = Store{ .idx = 1, .val = 42 };
    prog[1] = Local{ .idx = 2, .val = 7 };
    run(prog, 2, mem);
    printf("%d %d %d %d\n", mem[1], scratch[2], mem[0], mem[2]);
    return 0;
}
