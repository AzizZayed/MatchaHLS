#include <stdio.h>

/* Regression fixture for a real bug: tryFullyReduceSwitch (the NESTED-
   switch reduction path) required every writer of a given array, across
   the WHOLE nested switch, to share byte-identical index text, or it
   bailed the entire nested reduction outright -- unlike processSwitch
   (the top-level path), which groups writers by distinct index text
   instead. Found via chstone_mips.mt's real I-type dispatch: every
   variant writes reg[rt], but each variant has its own separate
   storage, so 'rt's printed text differs per variant even though it's
   the same logical field -- and the whole nested match (12+ named
   cases) fell back to residual, verbatim text as a result.

   This fixture reproduces the minimal shape: a nested match with two
   named cases writing the SAME array at genuinely DIFFERENT index text,
   plus a scalar-only wildcard. Fixed by grouping writers by distinct
   index text inside tryFullyReduceSwitch too, folding multiple groups
   upward as one muxed-index/muxed-value pair (a nested reduction can
   only contribute one (index, value) per array) -- correct because the
   groups partition by disjoint tag value, so only one branch of either
   ternary is ever live for a given tag. */
sumtype Instr {
    RType { int rd, rs, rt; },
    Addi { int rs, rt, imm; },
    Andi { int rs, rt, imm; },
};

int reg[8];
int pc;

void run(Instr *prog, int n) {
    int idx = 0;
    while (idx < n) {
        Instr instr = prog[idx];
        match (instr) {
            case RType { rd, rs, rt } => reg[rd] = reg[rs] + reg[rt];
            case _ =>
                match (instr) {
                    case Addi { rs, rt, imm } => reg[rt] = reg[rs] + imm;
                    case Andi { rs, rt, imm } => reg[rt] = reg[rs] & imm;
                    case _ => pc = 0;
                }
        }
        idx = idx + 1;
    }
}

int main(void) {
    reg[0] = 10; reg[1] = 6;
    Instr prog[3];
    prog[0] = (Instr){.tag = Instr_Addi, .as = {.Addi = {.rs = 0, .rt = 3, .imm = 5}}};
    prog[1] = (Instr){.tag = Instr_Andi, .as = {.Andi = {.rs = 1, .rt = 4, .imm = 3}}};
    prog[2] = (Instr){.tag = Instr_RType, .as = {.RType = {.rd = 5, .rs = 0, .rt = 1}}};
    run(prog, 3);
    printf("%d %d %d\n", reg[3], reg[4], reg[5]);
    return 0;
}
