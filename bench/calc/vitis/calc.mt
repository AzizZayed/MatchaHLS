// calc -- MatchaHLS source (sum-type + match), mem offchip.

#include <cstdint>
#include <cstdio>

typedef int32_t s32;

constexpr int PROG_SIZE = 64;
constexpr int STACK_SIZE = 32;

sumtype Op {
  Push { s32 imm; },
  Add,
  Sub,
  Mul,
  Div,
  Mod,
  Neg,
  Dup,
  Swap,
  Drop,
  Halt,
};

s32 run_calc(Op* prog) {
#pragma HLS INTERFACE m_axi port = prog offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE s_axilite port = prog
#pragma HLS INTERFACE s_axilite port = return
    Op prog_l[PROG_SIZE];
    for (int i = 0; i < PROG_SIZE; i++) prog_l[i] = prog[i];
    s32 stack[STACK_SIZE];
    int sp = 0;

    bool halted = false;
    int pc = 0;
    while (!halted) {
        Op op = prog_l[pc];
        s32 a, b;
        match (op) {
            case Push { imm } => { stack[sp] = imm; sp++; }
            case Add => { b = stack[sp - 1]; a = stack[sp - 2]; sp -= 1; stack[sp - 1] = a + b; }
            case Sub => { b = stack[sp - 1]; a = stack[sp - 2]; sp -= 1; stack[sp - 1] = a - b; }
            case Mul => { b = stack[sp - 1]; a = stack[sp - 2]; sp -= 1; stack[sp - 1] = a * b; }
            case Div => { b = stack[sp - 1]; a = stack[sp - 2]; sp -= 1; stack[sp - 1] = (b != 0) ? a / b : 0; }
            case Mod => { b = stack[sp - 1]; a = stack[sp - 2]; sp -= 1; stack[sp - 1] = (b != 0) ? a % b : 0; }
            case Neg => stack[sp - 1] = -stack[sp - 1];
            case Dup => { stack[sp] = stack[sp - 1]; sp++; }
            case Swap => { s32 t = stack[sp - 1]; stack[sp - 1] = stack[sp - 2]; stack[sp - 2] = t; }
            case Drop => sp--;
            case Halt => halted = true;
        }
        pc++;
    }
    return (sp > 0) ? stack[sp - 1] : 0;
}

static void init_prog(Op p[PROG_SIZE]) {
    for (int i = 0; i < PROG_SIZE; i++)
        p[i] = Halt;
}
static void check(const char *name, s32 got, s32 exp, int *pass, int *fail) {
    if (got == exp) {
        printf("PASS  %s = %d\n", name, (int)got);
        (*pass)++;
    } else {
        printf("FAIL  %s: expected %d, got %d\n", name, (int)exp, (int)got);
        (*fail)++;
    }
}
int main() {
    static Op prog[PROG_SIZE];
    int pass = 0, fail = 0;
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Push{ .imm = 3 };
        prog[p++] = Push{ .imm = 4 };
        prog[p++] = Add;
        prog[p++] = Push{ .imm = 5 };
        prog[p++] = Mul;
        prog[p++] = Halt;
        check("(3+4)*5", run_calc(prog), 35, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Push{ .imm = 20 };
        prog[p++] = Push{ .imm = 3 };
        prog[p++] = Mod;
        prog[p++] = Halt;
        check("20%3", run_calc(prog), 2, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Push{ .imm = 7 };
        prog[p++] = Dup;
        prog[p++] = Mul;
        prog[p++] = Neg;
        prog[p++] = Halt;
        check("-(7*7)", run_calc(prog), -49, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Push{ .imm = 10 };
        prog[p++] = Push{ .imm = 2 };
        prog[p++] = Push{ .imm = 3 };
        prog[p++] = Mul;
        prog[p++] = Sub;
        prog[p++] = Push{ .imm = 8 };
        prog[p++] = Swap;
        prog[p++] = Drop;
        prog[p++] = Halt;
        check("swap/drop -> 8", run_calc(prog), 8, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Push{ .imm = 100 };
        prog[p++] = Push{ .imm = 7 };
        prog[p++] = Div;
        prog[p++] = Halt;
        check("100/7", run_calc(prog), 14, &pass, &fail);
    }
    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}
