#include <stdio.h>

/* Regression fixture for two real bugs found while implementing
   recursive flattening's handling of a nested switch's reducible
   wildcard, both only caught by constructing a case where the "did a
   named tag write this sink" question and "did the wildcard fire"
   question can give genuinely different answers for the SAME sink:

   1. When NO named tag writes a sink but the wildcard does, the
      wildcard's value was applied UNCONDITIONALLY (ignoring whether a
      named tag had actually fired at all) instead of being gated by
      "no named tag matched" -- 'pc' here (99, unrelated to either
      named funct case) must stay 99 when a named tag fires, not get
      reset to the wildcard's value.
   2. An array sink (reg[rd]) written by every NAMED tag was treated as
      unconditionally written by the WHOLE nested switch, ignoring that
      a wildcard's existence means there's a reachable path (the
      wildcard firing) where it is NOT written at all -- reg[2] must
      stay at its initial value when the wildcard fires, not get
      overwritten by whatever the last-evaluated (but not-actually-
      selected) candidate happened to compute. */
sumtype Op { R { int rs, rt, rd, funct; }, Other, };

int run(Op *prog, int n, int *reg) {
    int pc = 99;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case R { rs, rt, rd, funct } =>
                switch (funct) {
                    case 1:
                        reg[rd] = reg[rs] + reg[rt];
                        break;
                    case 2:
                        reg[rd] = reg[rs] - reg[rt];
                        break;
                    default:
                        pc = 0;
                        break;
                }
            case Other => pc = pc;
        }
    }
    return pc;
}

int main(void) {
    int reg1[4] = { 10, 20, 0, 0 };
    Op named[1];
    named[0] = R{ .rs = 0, .rt = 1, .rd = 2, .funct = 1 };
    int pc1 = run(named, 1, reg1); /* sequenced before reading reg1[2]: C
        gives no guaranteed evaluation order for printf's own arguments,
        so combining the call and the read in one statement risks the
        array read happening before run() actually mutates it. */
    printf("%d %d\n", pc1, reg1[2]);

    int reg2[4] = { 10, 20, 0, 0 };
    Op wild[1];
    wild[0] = R{ .rs = 0, .rt = 1, .rd = 2, .funct = 55 };
    int pc2 = run(wild, 1, reg2);
    printf("%d %d\n", pc2, reg2[2]);
    return 0;
}
