#include <cstdint>
#include <cstdio>

typedef int32_t s32;

sumtype Op {
  M0 { s32 a; },
  M1 { s32 a; },
  M2 { s32 a; },
  M3 { s32 a; },
};

int run_micro(Op op) {
    #pragma HLS INTERFACE ap_none port=op
    #pragma HLS INTERFACE ap_none port=return
    #pragma HLS INTERFACE ap_ctrl_none port=return
  match (op) {
      case M0 { a } => return a * 1;
      case M1 { a } => return a * 2;
      case M2 { a } => return a * 3;
      case M3 { a } => return a * 4;
      case _ => return 0;
  }
}

int main() {
    int fail = 0;
    { int r = run_micro(M0{.a = 3}); if (r != 3) { printf("FAIL M0: got %d want 3\n", r); fail++; } else printf("PASS M0\n"); }
    { int r = run_micro(M1{.a = -5}); if (r != -10) { printf("FAIL M1: got %d want -10\n", r); fail++; } else printf("PASS M1\n"); }
    { int r = run_micro(M2{.a = 7}); if (r != 21) { printf("FAIL M2: got %d want 21\n", r); fail++; } else printf("PASS M2\n"); }
    { int r = run_micro(M3{.a = 3}); if (r != 12) { printf("FAIL M3: got %d want 12\n", r); fail++; } else printf("PASS M3\n"); }
    printf("\n%d passed, %d failed\n", 4 - fail, fail);
    return fail;
}
