// EXPECT: PASS
// Real-world stress test: a MIPS-like 32-bit instruction encoding with 15
// variants, using the portable 'uN'/'sN' spelling for both the underlying
// type ('u32') and every field (including a real-world use of 'sN' for a
// sign-extended immediate). Exercises: uN/sN as the underlying ': Type'
// (translated internally to uint32_t), multiple named fields sharing one
// bit-type declaration ('u5 rs, rt, rd, shamt'), and a discriminant
// ('u6', the opcode) consistently positioned across all 15 variants.
//
// ADDIU $t0, $t1, -100 (opcode=9, rs=9, rt=8, imm=-100) must encode to
// exactly 0x2528FF9C, matching real MIPS ISA bit layout (verified by hand).
#include <stdio.h>
#include <stdint.h>
#include <assert.h>

sumtype Inst : u32 {
  R     { u6 = 0; u5 rs, rt, rd, shamt; u6 funct; },
  J     { u6 = 2; u26 addr; },
  Jal   { u6 = 3; u26 addr; },
  Addiu { u6 = 9; u5 rs, rt; s16 imm; },
  Andi  { u6 = 12; u5 rs, rt; u16 imm; },
  Ori   { u6 = 13; u5 rs, rt; u16 imm; },
  Xori  { u6 = 14; u5 rs, rt; u16 imm; },
  Lw    { u6 = 35; u5 rs, rt; s16 imm; },
  Sw    { u6 = 43; u5 rs, rt; s16 imm; },
  Lui   { u6 = 15; u5 rs, rt; s16 imm; },
  Beq   { u6 = 4; u5 rs, rt; s16 imm; },
  Bne   { u6 = 5; u5 rs, rt; s16 imm; },
  Bgez  { u6 = 1; u5 rs, rt; s16 imm; },
  Slti  { u6 = 10; u5 rs, rt; s16 imm; },
  Sltiu { u6 = 11; u5 rs, rt; u16 imm; },
};

int main(void) {
    Inst i = Addiu{ .rs = 9, .rt = 8, .imm = -100 };
    assert(i == 0x2528FF9CU);

    match (i) {
        case R { rs, rt, rd, shamt, funct } => assert(0);
        case J { addr } => assert(0);
        case Jal { addr } => assert(0);
        case Addiu { rs, rt, imm } => {
            assert(rs == 9);
            assert(rt == 8);
            assert(imm == -100);
        }
        case Andi { rs, rt, imm } => assert(0);
        case Ori { rs, rt, imm } => assert(0);
        case Xori { rs, rt, imm } => assert(0);
        case Lw { rs, rt, imm } => assert(0);
        case Sw { rs, rt, imm } => assert(0);
        case Lui { rs, rt, imm } => assert(0);
        case Beq { rs, rt, imm } => assert(0);
        case Bne { rs, rt, imm } => assert(0);
        case Bgez { rs, rt, imm } => assert(0);
        case Slti { rs, rt, imm } => assert(0);
        case Sltiu { rs, rt, imm } => assert(0);
    }
    printf("ok\n");
    return 0;
}
