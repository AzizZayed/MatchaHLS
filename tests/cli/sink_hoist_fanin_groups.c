#include <stdio.h>

/* Regression fixture for build_mux's group-COUNT formula, confirmed
   against the ORIGINAL Python prototype's real reference outputs
   (packet_filter.mt vs. cpu_onchip.mt's actual generated
   *_matchopt3.cpp files): splitting N items into exactly `fanin` groups
   can strand a group down to size 1 (e.g. this file's 4 named variants
   at --max-fan-in=3 would naively split as {2,1,1}), which the real
   algorithm avoids by reducing the group count until every group has
   at least 2 members -- here, 2 groups of 2 instead of 3 groups of
   {2,1,1}. Deliberately exactly 4 variants (not 6+, which wouldn't
   trigger the reduction: 6/2 == 3 == fanin already, no stranding). */
sumtype Op { A, B, C, D, };

int run(Op *prog, int n) {
    int acc = 0;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case A => acc = 10;
            case B => acc = 20;
            case C => acc = 30;
            case D => acc = 40;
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
