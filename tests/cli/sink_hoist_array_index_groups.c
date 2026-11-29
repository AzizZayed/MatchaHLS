#include <stdio.h>

/* Regression fixture for the per-(array,distinct-index)-group fix: an
   array written at TWO genuinely different index expressions by
   different cases must NOT force each other to residual just because
   they share the same array variable -- confirmed against calc.mt's own
   real reference output ('stack[sp]' and 'stack[sp-1]'-style writers
   commit as two SEPARATE, independent statements). Before this fix,
   'arr' being written at both index 0 (SetA/Combine) and index 1 (SetB)
   downgraded EVERY writer of 'arr' back to residual, all-or-nothing.

   'Weird' writes the SAME array at TWO DISTINCT indices within ONE case
   -- a genuine alias hazard (mirroring calc's own SWAP), unrelated to
   the index-grouping fix, and must still correctly stay residual. */
sumtype Op {
    SetA { int val; },
    SetB { int val; },
    Combine,
    Weird,
};

int run(Op *prog, int n) {
    int arr[4] = { 0, 0, 0, 0 };
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case SetA { val } => arr[0] = val;
            case SetB { val } => arr[1] = val;
            case Combine => arr[0] = arr[0] + arr[1];
            case Weird => { arr[0] = 1; arr[1] = 2; }
        }
    }
    return arr[0] * 100 + arr[1];
}

int main(void) {
    Op prog[4];
    prog[0] = SetA{ .val = 5 };
    prog[1] = SetB{ .val = 7 };
    prog[2] = Combine{};
    prog[3] = Weird{};
    printf("%d\n", run(prog, 4));
    return 0;
}
