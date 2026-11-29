// turtle -- MatchaHLS source (sum-type + match), mem onchip.

#include <cstdint>

typedef int32_t s32;
typedef uint8_t u8;

constexpr int PROG_SIZE = 128;
constexpr int DISP_W = 32, DISP_H = 32;
constexpr int DISP_SIZE = DISP_W * DISP_H;
static const s32 DX[4] = {1, 0, -1, 0};
static const s32 DY[4] = {0, 1, 0, -1};

sumtype Cmd {
  Fwd,
  Turn,
  Penup,
  Pendown,
  Home,
  Halt,
};

void run_turtle(Cmd* prog, u8* disp) {
#pragma HLS INTERFACE m_axi port = prog offset = slave bundle = gmem0 depth = PROG_SIZE
#pragma HLS INTERFACE m_axi port = disp offset = slave bundle = gmem1 depth = DISP_SIZE
#pragma HLS INTERFACE s_axilite port = prog
#pragma HLS INTERFACE s_axilite port = disp
#pragma HLS INTERFACE s_axilite port = return
    Cmd prog_l[PROG_SIZE];
    for (int i = 0; i < PROG_SIZE; i++) prog_l[i] = prog[i];
    u8 disp_l[DISP_SIZE];
    for (int i = 0; i < DISP_SIZE; i++) disp_l[i] = disp[i];
    s32 x = 0, y = 0;
    int heading = 0;
    bool pen = true;

    bool halted = false;
    int pc = 0;
    while (!halted) {
        Cmd c = prog_l[pc];
        match (c) {
            case Fwd => {
                s32 nx = (x + DX[heading]) & (DISP_W - 1);
                s32 ny = (y + DY[heading]) & (DISP_H - 1);
                x = nx;
                y = ny;
                if (pen) disp_l[ny * DISP_W + nx]++;
            }
            case Turn => heading = (heading + 1) & 3;
            case Penup => pen = false;
            case Pendown => pen = true;
            case Home => {
                x = 0;
                y = 0;
                heading = 0;
            }
            case Halt => halted = true;
        }
        pc++;
    }
    for (int i = 0; i < DISP_SIZE; i++) disp[i] = disp_l[i];
}

#include <cstdio>

static void init_prog(Cmd p[PROG_SIZE]) {
    for (int i = 0; i < PROG_SIZE; i++) p[i] = Halt;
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
static s32 cell(const u8 d[DISP_SIZE], int cx, int cy) {
    return (s32)d[cy * DISP_W + cx];
}
static s32 total(const u8 d[DISP_SIZE]) {
    s32 t = 0;
    for (int i = 0; i < DISP_SIZE; i++) t += d[i];
    return t;
}
int main() {
    static Cmd prog[PROG_SIZE];
    static u8 disp[DISP_SIZE];
    int pass = 0, fail = 0;
    {
        // A 4x4 square: four sides of 4 FWDs, turning left at each corner.
        // Starts at (0,0) facing +x, so the first FWD draws (1,0).
        init_prog(prog);
        int p = 0;
        for (int side = 0; side < 4; side++) {
            for (int i = 0; i < 4; i++) prog[p++] = Fwd;
            prog[p++] = Turn;
        }
        prog[p++] = Halt;
        for (int i = 0; i < DISP_SIZE; i++) disp[i] = 0;
        run_turtle(prog, disp);
        // 16 FWDs, all pen-down, each landing on a distinct cell of the ring.
        check("square.total", total(disp), 16, &pass, &fail);
        check("square.corner", cell(disp, 4, 0), 1, &pass, &fail);
        check("square.far", cell(disp, 4, 4), 1, &pass, &fail);
        check("square.back_home", cell(disp, 0, 0), 1, &pass, &fail);
        check("square.inside", cell(disp, 2, 2), 0, &pass, &fail);
    }
    {
        // Pen control: draw 3, lift, move 3, drop, draw 3.
        init_prog(prog);
        int p = 0;
        for (int i = 0; i < 3; i++) prog[p++] = Fwd;
        prog[p++] = Penup;
        for (int i = 0; i < 3; i++) prog[p++] = Fwd;
        prog[p++] = Pendown;
        for (int i = 0; i < 3; i++) prog[p++] = Fwd;
        prog[p++] = Halt;
        for (int i = 0; i < DISP_SIZE; i++) disp[i] = 0;
        run_turtle(prog, disp);
        check("pen.total", total(disp), 6, &pass, &fail);
        check("pen.drawn", cell(disp, 3, 0), 1, &pass, &fail);
        check("pen.lifted", cell(disp, 5, 0), 0, &pass, &fail);
        check("pen.resumed", cell(disp, 9, 0), 1, &pass, &fail);
    }
    {
        // Retrace: walk 2 out and 2 back, so two cells are drawn twice.
        // Also exercises HOME (jump back without drawing).
        init_prog(prog);
        int p = 0;
        prog[p++] = Fwd;
        prog[p++] = Fwd;
        prog[p++] = Turn;
        prog[p++] = Turn;
        prog[p++] = Fwd;
        prog[p++] = Fwd;
        prog[p++] = Home;
        prog[p++] = Fwd;
        prog[p++] = Halt;
        for (int i = 0; i < DISP_SIZE; i++) disp[i] = 0;
        run_turtle(prog, disp);
        // draws (1,0) (2,0) then back (1,0) (0,0); HOME then FWD draws (1,0) again
        check("retrace.c10", cell(disp, 1, 0), 3, &pass, &fail);
        check("retrace.c20", cell(disp, 2, 0), 1, &pass, &fail);
        check("retrace.c00", cell(disp, 0, 0), 1, &pass, &fail);
        check("retrace.total", total(disp), 5, &pass, &fail);
    }
    {
        // Wrap: from (0,0) turn 180 and step, landing on (31,0).
        init_prog(prog);
        int p = 0;
        prog[p++] = Turn;
        prog[p++] = Turn;
        prog[p++] = Fwd;
        prog[p++] = Halt;
        for (int i = 0; i < DISP_SIZE; i++) disp[i] = 0;
        run_turtle(prog, disp);
        check("wrap.cell", cell(disp, DISP_W - 1, 0), 1, &pass, &fail);
        check("wrap.total", total(disp), 1, &pass, &fail);
    }
    printf("\n%d passed, %d failed\n", pass, fail);
    return fail;
}
