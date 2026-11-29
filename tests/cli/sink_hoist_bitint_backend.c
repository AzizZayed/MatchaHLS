#include <stdint.h>
#include <stdio.h>

/* Regression fixture for a real bug found via chstone_mips.mt under
   --hls=vitis: a non-scalar --bitint-backend type (ap_uint<N>/ap_int<N>/
   ac_int<N,S>/...) is a genuine C++ class, so using an extracted field in
   ordinary arithmetic (or converting it to a native integer, as
   'acc = (int)imm;' below needs) is represented in the AST as a
   real CXXMemberCallExpr (the conversion operator) or CXXOperatorCallExpr
   (an overloaded arithmetic/comparison operator) -- both of which are
   CallExpr subclasses. Sink-hoist's reducibility check originally treated
   ANY call as disqualifying (correct for a genuine, unanalyzable function
   call, wrong for this compiler-inserted, provably pure conversion), so
   under a non-scalar backend EVERY case fell back to residual, silently
   defeating almost all of the hoisting -- transpiled fine, compiled fine,
   ran correctly, just producing far more conservative output than
   intended. This must still hoist correctly (not silently degrade to
   all-residual) under a non-scalar backend. */
sumtype Op : u8 {
    Push { u2 = 0; u6 imm; },
    Add  { u2 = 1; u6 unused1; },
    Sub  { u2 = 2; u6 unused2; },
};

int run(Op *prog, int n) {
    int acc = 0;
    for (int i = 0; i < n; i++) {
        Op ins = prog[i];
        match (ins) {
            case Push { imm } => acc = (int)imm;
            case Add => acc = acc + 1;
            case Sub => acc = acc - 1;
        }
    }
    return acc;
}

int main(void) {
    Op prog[3];
    prog[0] = Push{ .imm = 5 };
    prog[1] = Add;
    prog[2] = Add;
    printf("%d\n", run(prog, 3));
    return 0;
}
