#include <stdio.h>

/* Regression fixture for a real scope-leak bug: recursive flattening was
   never gated by --sink-hoist=match/all, so a hand-written nested switch
   (like switch(funct) below) got swept into recursive flattening even
   under --sink-hoist=match, purely because it happened to be textually
   nested inside an eligible match arm -- contradicting match scope's own
   contract of "only touch switches that came from match syntax".

   Under --sink-hoist=match: switch(funct) must stay completely untouched
   (verbatim, guarded), while Other's write still hoists independently.
   Under --sink-hoist=all: switch(funct) must fully flatten (no 'switch'
   left at all), exactly like sink_hoist_recursive_flatten.c. */
sumtype Op {
    R { int funct; },
    Other { int val; },
};

int run(Op *prog, int n) {
    int acc = 0;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case R { funct } =>
                switch (funct) {
                    case 1:
                        acc = acc + 10;
                        break;
                    case 2:
                        acc = acc + 20;
                        break;
                    default:
                        acc = acc - 1;
                        break;
                }
            case Other { val } => acc = acc + val;
        }
    }
    return acc;
}

int main(void) {
    Op prog[3];
    prog[0] = R{ .funct = 1 };
    prog[1] = Other{ .val = 5 };
    prog[2] = R{ .funct = 99 };
    printf("%d\n", run(prog, 3));
    return 0;
}
