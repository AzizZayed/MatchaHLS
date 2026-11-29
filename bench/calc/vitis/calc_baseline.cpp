#include <cstdint>
#include <cstdio>

// calc -- toolchain vitis, unoptimized hand-written baseline (optimizer/ reads this)

typedef int32_t s32;
constexpr int PROG_SIZE = 64;
constexpr int STACK_SIZE = 32;

enum OpTag { PUSH, ADD, SUB, MUL, DIV, MOD, NEG, DUP, SWAP, DROP, HALT };

struct PushData {
    s32 imm;
};

union OpData {
    PushData push;
};

struct Op {
    OpTag tag;
    OpData data;
    Op() : tag(HALT), data{} {
    }
    Op(OpTag t, const OpData &d) : tag(t), data(d) {
    }
    // no designated initialisers: the Vitis cosim testbench preprocessor drops
    // them silently, which would zero the payload
    static Op push(s32 v) {
        return Op(PUSH, OpData{PushData{v}});
    }
    static Op add() {
        return Op(ADD, OpData{});
    }
    static Op sub() {
        return Op(SUB, OpData{});
    }
    static Op mul() {
        return Op(MUL, OpData{});
    }
    static Op div_() {
        return Op(DIV, OpData{});
    }
    static Op mod() {
        return Op(MOD, OpData{});
    }
    static Op neg() {
        return Op(NEG, OpData{});
    }
    static Op dup() {
        return Op(DUP, OpData{});
    }
    static Op swap() {
        return Op(SWAP, OpData{});
    }
    static Op drop() {
        return Op(DROP, OpData{});
    }
    static Op halt() {
        return Op(HALT, OpData{});
    }
};

s32 run_calc(Op *prog) {
#pragma HLS INTERFACE m_axi port = prog offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE s_axilite port = prog
#pragma HLS INTERFACE s_axilite port = return
    Op prog_l[PROG_SIZE];
    for (int i = 0; i < PROG_SIZE; i++)
        prog_l[i] = prog[i];
    s32 stack[STACK_SIZE];
    int sp = 0;

    bool halted = false;
    int pc = 0;
    while (!halted) {
        Op op = prog_l[pc];
        s32 a, b;
        switch (op.tag) {
        case PUSH:
            stack[sp] = op.data.push.imm;
            sp++;
            break;
        case ADD:
            b = stack[sp - 1];
            a = stack[sp - 2];
            sp -= 1;
            stack[sp - 1] = a + b;
            break;
        case SUB:
            b = stack[sp - 1];
            a = stack[sp - 2];
            sp -= 1;
            stack[sp - 1] = a - b;
            break;
        case MUL:
            b = stack[sp - 1];
            a = stack[sp - 2];
            sp -= 1;
            stack[sp - 1] = a * b;
            break;
        case DIV:
            b = stack[sp - 1];
            a = stack[sp - 2];
            sp -= 1;
            stack[sp - 1] = (b != 0) ? a / b : 0;
            break;
        case MOD:
            b = stack[sp - 1];
            a = stack[sp - 2];
            sp -= 1;
            stack[sp - 1] = (b != 0) ? a % b : 0;
            break;
        case NEG:
            stack[sp - 1] = -stack[sp - 1];
            break;
        case DUP:
            stack[sp] = stack[sp - 1];
            sp++;
            break;
        case SWAP: {
            s32 t = stack[sp - 1];
            stack[sp - 1] = stack[sp - 2];
            stack[sp - 2] = t;
            break;
        }
        case DROP:
            sp--;
            break;
        case HALT:
            halted = true;
            break;
        }
        pc++;
    }
    return (sp > 0) ? stack[sp - 1] : 0;
}

static void init_prog(Op p[PROG_SIZE]) {
    for (int i = 0; i < PROG_SIZE; i++)
        p[i] = Op::halt();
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
        prog[p++] = Op::push(3);
        prog[p++] = Op::push(4);
        prog[p++] = Op::add();
        prog[p++] = Op::push(5);
        prog[p++] = Op::mul();
        prog[p++] = Op::halt();
        check("(3+4)*5", run_calc(prog), 35, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Op::push(20);
        prog[p++] = Op::push(3);
        prog[p++] = Op::mod();
        prog[p++] = Op::halt();
        check("20%3", run_calc(prog), 2, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Op::push(7);
        prog[p++] = Op::dup();
        prog[p++] = Op::mul();
        prog[p++] = Op::neg();
        prog[p++] = Op::halt();
        check("-(7*7)", run_calc(prog), -49, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Op::push(10);
        prog[p++] = Op::push(2);
        prog[p++] = Op::push(3);
        prog[p++] = Op::mul();
        prog[p++] = Op::sub();
        prog[p++] = Op::push(8);
        prog[p++] = Op::swap();
        prog[p++] = Op::drop();
        prog[p++] = Op::halt();
        check("swap/drop -> 8", run_calc(prog), 8, &pass, &fail);
    }
    {
        init_prog(prog);
        int p = 0;
        prog[p++] = Op::push(100);
        prog[p++] = Op::push(7);
        prog[p++] = Op::div_();
        prog[p++] = Op::halt();
        check("100/7", run_calc(prog), 14, &pass, &fail);
    }
    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}
