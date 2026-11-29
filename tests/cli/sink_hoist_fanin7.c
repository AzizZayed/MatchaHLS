#include <stdio.h>

/* Regression fixture for build_mux's chunk-size algorithm, ported
   directly from the real Python `rec()` (confirmed by reading
   optimizer/passes.py AND by actually running optimizer.py against
   calc.mt's baseline and diffing the byte-for-byte identical output):
   chunk = ceil(N / fanin), a FIXED size, partitioned front-to-back with
   the remainder absorbed entirely by the LAST chunk -- not N evenly-
   sized groups with the remainder spread across the first few (an
   earlier, wrong guess). 7 named variants, all writing the same sink,
   at --max-fan-in=3: chunk = ceil(7/3) = 3, giving groups of sizes
   {3,3,1} (bounds 'tag<3'/'tag<6'), NOT {3,2,2} (bounds 'tag<3'/'tag<5')
   which the wrong formula would produce. */
sumtype Op { A, B, C, D, E, F, G, };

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
            case F => acc = 6;
            case G => acc = 7;
        }
    }
    return acc;
}

int main(void) {
    Op prog[1];
    prog[0] = D;
    printf("%d\n", run(prog, 1));
    return 0;
}
