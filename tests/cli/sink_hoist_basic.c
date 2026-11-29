#include <stdio.h>

/* Regression fixture for --sink-hoist (milestone 10). Exercises, in one
   small tagged-union dispatch loop:
     - a scalar sink ('acc') mux with a reducible wildcard fold-in;
     - an array sink ('mem') write, guarded by its writer predicate;
     - an off-chip guarded read ('data[idx]', data being a pointer param);
     - the cross-sink ordering hazard found via chstone_mips.mt: Call's
       'link[0] = pc; pc = target;' writes TWO sinks from ONE case, where
       the array sink's value must see pc's OLD value, not whatever the
       scalar pc sink's own commit already wrote it to. Sink-hoist must
       compute every sink's candidate value from pre-commit state BEFORE
       committing ANY sink, not sink-by-sink. */
sumtype Op {
    Push { int imm; },
    Add,
    Call { int target; },
    Ret,
    Halt,
    Store { int idx, val; },
    Load { int idx; },
};

int run(Op *prog, int *data, int *mem) {
    int acc = 0;
    int link[1];
    int pc = 0;
    int guard = 0;
    while (pc >= 0) {
        if (++guard > 100)
            return -999; /* fail fast instead of hanging on a regression */
        int next_pc = pc + 1;
        Op ins = prog[pc];
        pc = next_pc;
        match (ins) {
            case Push { imm } => acc = imm;
            case Add => acc = acc + 1;
            case Call { target } => {
                link[0] = pc;
                pc = target;
            }
            case Ret => pc = link[0];
            case Halt => pc = -1;
            case Store { idx, val } => mem[idx] = val;
            case Load { idx } => acc = data[idx];
            case _ => acc = acc;
        }
    }
    return acc;
}

int main(void) {
    Op prog[5];
    prog[0] = Push{ .imm = 5 };
    prog[1] = Call{ .target = 3 };
    prog[2] = Halt;
    prog[3] = Add;
    prog[4] = Ret;
    int data[1] = { 0 };
    int mem[1] = { 0 };
    printf("%d\n", run(prog, data, mem));
    return 0;
}
