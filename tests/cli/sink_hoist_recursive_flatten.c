#include <stdio.h>

/* Regression fixture for recursive flattening (milestone 10 extension):
   a switch NESTED inside an otherwise-reducible case's own body can
   itself be fully reduced and merged upward into the enclosing match's
   own per-sink mux, exactly as if the enclosing case had computed the
   value directly -- rather than staying a residual, verbatim block just
   because "this case contains a switch statement". This fixture writes
   ONLY a scalar sink from both the outer match and the nested switch (no
   array involved at all), so there's no possible array-index conflict
   with any other arm -- the clean, best-case scenario where flattening
   fully succeeds and the nested switch disappears from the output
   entirely, merged directly into the outer 'acc' commit. */
sumtype Op { R { int funct; }, Simple, };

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
            case Simple => acc = acc + 100;
        }
    }
    return acc;
}

int main(void) {
    Op prog[3];
    prog[0] = R{ .funct = 1 };
    prog[1] = Simple;
    prog[2] = R{ .funct = 99 };
    printf("%d\n", run(prog, 3));
    return 0;
}
