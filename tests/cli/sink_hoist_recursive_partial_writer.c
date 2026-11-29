#include <stdio.h>

/* Regression fixture for a real bug in tryFullyReduceSwitch's scalar
   commit logic, found only once the per-(array,index)-group fix let
   chstone_mips.mt's real R-type case actually keep its recursively
   flattened form (previously it always fell back to residual anyway,
   for an unrelated reason, so this path was never exercised): a scalar
   sink written by only SOME (not all, not none) of a nested switch's
   named cases, with a wildcard also present, was gated by "did ANY
   named tag fire" instead of "did one of THIS SINK'S OWN writer tags
   fire" -- so a named tag that does NOT write the sink incorrectly
   still applied the mux built for the tags that DO (chstone_mips.mt's
   real Lo/Hi/hilo, written only by MULT/MULTU out of 16 ALU ops).

   Here, 'flag' is written only by funct==1, not by funct==2 or the
   wildcard -- funct==2 firing must leave 'flag' at its untouched value,
   not silently pick up funct==1's candidate. */
sumtype Op {
    R { int funct; },
    Other,
};

void run(Op *prog, int n, int initial_flag) {
    int acc = 0;
    int flag = initial_flag;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case R { funct } =>
                switch (funct) {
                    case 1:
                        acc = acc + 10;
                        flag = 1;
                        break;
                    case 2:
                        acc = acc + 20;
                        break;
                    default:
                        acc = acc - 1;
                        break;
                }
            case Other => acc = acc + 100;
        }
    }
    printf("%d %d\n", acc, flag);
}

int main(void) {
    Op named1[1];
    named1[0] = R{ .funct = 1 };
    run(named1, 1, 42); /* funct==1 DOES write flag -> "10 1" */

    Op named2[1];
    named2[0] = R{ .funct = 2 };
    run(named2, 1, 42); /* funct==2 does NOT write flag -> "20 42" */

    Op wild[1];
    wild[0] = R{ .funct = 99 };
    run(wild, 1, 42); /* wildcard fires, does NOT write flag -> "-1 42" */

    return 0;
}
