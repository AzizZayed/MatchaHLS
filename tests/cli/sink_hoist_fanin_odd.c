#include <stdio.h>

/* Regression fixture for build_mux's group-COUNT formula, corrected a
   second time after searching bench/**'s wider *_optN.cpp naming scheme
   (a separate reference set from *_matchoptN.cpp) plus the purpose-built
   micro/micro2 synthetic stress-test suite. An earlier fix (max(2,
   min(fanin, floor(N/2)))) matched every case found so far, but
   diverged for this exact shape: calc.mt's real 5-tag sink at BOTH
   --max-fan-in=3 and --max-fan-in=4 splits into 3 groups of {2,2,1}
   (confirmed identical in calc_opt3.cpp/calc_opt4.cpp), not the 2
   groups of {3,2} that formula predicts. The real formula is
   NumGroups = min(fanin, ceil(N/2)). 5 named variants deliberately
   chosen to reproduce this exact real-world shape. */
sumtype Op { A, B, C, D, E, };

int run(Op *prog, int n) {
    int acc = 0;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case A => acc = 1;
            case B => acc = 2;
            case C => acc = 3;
            case D => acc = 4;
            case E => acc = 5;
        }
    }
    return acc;
}

int main(void) {
    Op prog[1];
    prog[0] = C;
    printf("%d\n", run(prog, 1));
    return 0;
}
