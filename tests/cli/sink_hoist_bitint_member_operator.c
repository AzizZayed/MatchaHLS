#include <stdio.h>
#include <stdint.h>

/* Regression fixture for a real bug found via chstone_mips.mt's real
   Lui case ('reg[rt] = imm << 16;'): CaseInterpreter::interpret()'s
   statement dispatch didn't unwrap an ExprWithCleanups node, silently
   marking the whole case non-reducible (falling into the "unrecognized
   statement" fallback) whenever a full-expression materializes a
   class-typed temporary needing cleanup tracking -- reachable whenever
   a bit-precise field is combined using an operator the backend class
   actually defines as a member (here, '<<' -- ap_int/ac_int/sc_int's
   own operator<</operator>>/operator|), rather than an operator the
   class does NOT define, which forces an early native conversion and
   never produces this wrapper. Every sibling case in chstone_mips.mt
   that instead used +, -, &, ^, or an explicit native cast before
   combining never triggered this, which is why it went unnoticed until
   this exact shape. Fixed by unwrapping ExprWithCleanups before
   dispatching on the statement's real class. */
sumtype Instr : u16 {
    A { u1 = 0; u15 payload; },
    B { u1 = 1; s15 imm; },
};

int reg[4];

void run(Instr *prog, int n) {
    int idx = 0;
    while (idx < n) {
        Instr instr = prog[idx];
        match (instr) {
            case A { payload } => reg[0] = payload + 1;
            case B { imm } => reg[1] = imm << 1;
        }
        idx = idx + 1;
    }
}

int main(void) {
    Instr prog[2];
    prog[0] = A{ .payload = 5 };
    prog[1] = B{ .imm = -3 };
    run(prog, 2);
    printf("%d %d\n", reg[0], reg[1]);
    return 0;
}
