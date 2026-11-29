// cpu -- MatchaHLS source (sum-type + match), mem onchip.

#include <cstdint>

typedef uint8_t u8;
typedef int8_t s8;
typedef uint16_t u16;
typedef int16_t s16;

constexpr int REGFILE_SIZE = 16;
constexpr int PROG_SIZE = 64;
constexpr int MEM_SIZE = 1 << 12;

sumtype Instr {
  Add { u8 rd, rs1, rs2; },
  Sub { u8 rd, rs1, rs2; },
  Mul { u8 rd, rs1, rs2; },
  And { u8 rd, rs1, rs2; },
  Or { u8 rd, rs1, rs2; },
  Xor { u8 rd, rs1, rs2; },
  Shl { u8 rd, rs, shamt; },
  Shr { u8 rd, rs, shamt; },
  Sar { u8 rd, rs, shamt; },
  Li { u8 rd; s8 imm; },
  Load { u8 rd, rs; s8 offset; },
  Store { u8 rs_val, rs_addr; s8 offset; },
  Beq { u8 rs1, rs2, target; },
  Bne { u8 rs1, rs2, target; },
  Jmp { u16 target; },
  Halt,
};

void run_program(Instr* progmem, s16* mem) {
#pragma HLS INTERFACE m_axi port = progmem offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE m_axi port = mem offset = slave bundle = gmem1 depth = MEM_SIZE
#pragma HLS INTERFACE s_axilite port = progmem
#pragma HLS INTERFACE s_axilite port = mem
#pragma HLS INTERFACE s_axilite port = return
  Instr prog_l[PROG_SIZE];
  for (int i = 0; i < PROG_SIZE; i++) prog_l[i] = progmem[i];
  s16 dmem[MEM_SIZE];
  for (int i = 0; i < MEM_SIZE; i++) dmem[i] = mem[i];
  s16 regfile[REGFILE_SIZE];
#pragma HLS ARRAY_PARTITION variable = regfile type = complete
  for (int i = 0; i < REGFILE_SIZE; i++) regfile[i] = 0;

  u16 pc = 0;
  bool halted = false;
  while (!halted) {
    Instr instr = prog_l[pc];
    u16 next_pc = pc + 1;
    match (instr) {
      case Add { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] + regfile[rs2];
      case Sub { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] - regfile[rs2];
      case Mul { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] * regfile[rs2];
      case And { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] & regfile[rs2];
      case Or { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] | regfile[rs2];
      case Xor { rd, rs1, rs2 } => regfile[rd] = regfile[rs1] ^ regfile[rs2];
      case Shl { rd, rs, shamt } => regfile[rd] = regfile[rs] << shamt;
      case Shr { rd, rs, shamt } => regfile[rd] = (s16)((u16) regfile[rs] >> shamt);
      case Sar { rd, rs, shamt } => regfile[rd] = regfile[rs] >> shamt;
      case Li { rd, imm } => regfile[rd] = imm;
      case Load { rd, rs, offset } => regfile[rd] = dmem[regfile[rs] + offset];
      case Store { rs_val, rs_addr, offset } => dmem[regfile[rs_addr] + offset] = regfile[rs_val];
      case Beq { rs1, rs2, target } => if (regfile[rs1] == regfile[rs2]) next_pc = target;
      case Bne { rs1, rs2, target } => if (regfile[rs1] != regfile[rs2]) next_pc = target;
      case Jmp { target } => next_pc = target;
      case Halt => halted = true;
    }
    pc = next_pc;
  }

  for (int i = 0; i < MEM_SIZE; i++) mem[i] = dmem[i];
}

#include <cstdio>

static void init_program(Instr progmem[PROG_SIZE]) {
    for (int i = 0; i < PROG_SIZE; i++) progmem[i] = Halt;
}

int main() {
    static s16 mem[MEM_SIZE] = {};
    int pass = 0, fail = 0;

    { // Test 1: iterative Fibonacci, fib(10) = 55
        static Instr progmem[PROG_SIZE];
        init_program(progmem);
        int p = 0;
        progmem[p++] = Li{ .rd = 1, .imm = 0 };
        progmem[p++] = Li{ .rd = 2, .imm = 1 };
        progmem[p++] = Li{ .rd = 3, .imm = 10 };
        progmem[p++] = Li{ .rd = 4, .imm = 0 };
        progmem[p++] = Li{ .rd = 5, .imm = 1 };
        progmem[p++] = Beq{ .rs1 = 3, .rs2 = 4, .target = 11 };
        progmem[p++] = Add{ .rd = 6, .rs1 = 1, .rs2 = 2 };
        progmem[p++] = Add{ .rd = 1, .rs1 = 2, .rs2 = 4 };
        progmem[p++] = Add{ .rd = 2, .rs1 = 6, .rs2 = 4 };
        progmem[p++] = Sub{ .rd = 3, .rs1 = 3, .rs2 = 5 };
        progmem[p++] = Jmp{ .target = 5 };
        progmem[p++] = Store{ .rs_val = 1, .rs_addr = 4, .offset = 0 };
        progmem[p++] = Halt;
        mem[0] = -1;
        run_program(progmem, mem);
        s16 r = mem[0];
        if (r == 55) {
            printf("PASS  FIB: fib(10) = %d\n", (int)r);
            pass++;
        } else {
            printf("FAIL  FIB: expected 55, got %d\n", (int)r);
            fail++;
        }
    }
    { // Test 2: sum a 5-element array from memory
        static Instr progmem[PROG_SIZE];
        init_program(progmem);
        int p = 0;
        progmem[p++] = Li{ .rd = 1, .imm = 100 };
        progmem[p++] = Li{ .rd = 2, .imm = 5 };
        progmem[p++] = Li{ .rd = 3, .imm = 0 };
        progmem[p++] = Li{ .rd = 4, .imm = 0 };
        progmem[p++] = Li{ .rd = 5, .imm = 1 };
        progmem[p++] = Load{ .rd = 6, .rs = 1, .offset = 0 };
        progmem[p++] = Add{ .rd = 3, .rs1 = 3, .rs2 = 6 };
        progmem[p++] = Add{ .rd = 1, .rs1 = 1, .rs2 = 5 };
        progmem[p++] = Sub{ .rd = 2, .rs1 = 2, .rs2 = 5 };
        progmem[p++] = Bne{ .rs1 = 2, .rs2 = 4, .target = 5 };
        progmem[p++] = Store{ .rs_val = 3, .rs_addr = 4, .offset = 0 };
        progmem[p++] = Halt;
        mem[100] = 3;
        mem[101] = 7;
        mem[102] = 11;
        mem[103] = 19;
        mem[104] = 2;
        mem[0] = -1;
        run_program(progmem, mem);
        s16 r = mem[0];
        if (r == 42) {
            printf("PASS  SUM: 3+7+11+19+2 = %d\n", (int)r);
            pass++;
        } else {
            printf("FAIL  SUM: expected 42, got %d\n", (int)r);
            fail++;
        }
    }
    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}
