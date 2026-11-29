#include <cstdint>
#include <cstdio>

typedef int32_t s32;

sumtype Op {
  M0 { s32 a; },
  M1 { s32 a; },
  M2 { s32 a; },
  M3 { s32 a; },
  M4 { s32 a; },
  M5 { s32 a; },
  M6 { s32 a; },
  M7 { s32 a; },
  M8 { s32 a; },
  M9 { s32 a; },
  M10 { s32 a; },
  M11 { s32 a; },
  M12 { s32 a; },
  M13 { s32 a; },
  M14 { s32 a; },
  M15 { s32 a; },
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
      case M4 { a } => return a * 5;
      case M5 { a } => return a * 6;
      case M6 { a } => return a * 7;
      case M7 { a } => return a * 8;
      case M8 { a } => return a * 9;
      case M9 { a } => return a * 10;
      case M10 { a } => return a * 11;
      case M11 { a } => return a * 12;
      case M12 { a } => return a * 13;
      case M13 { a } => return a * 14;
      case M14 { a } => return a * 15;
      case M15 { a } => return a * 16;
      case _ => return 0;
  }
}

int main() {
    int fail = 0;
    { int r = run_micro(M0{.a = 3}); if (r != 3) { printf("FAIL M0: got %d want 3\n", r); fail++; } else printf("PASS M0\n"); }
    { int r = run_micro(M1{.a = -5}); if (r != -10) { printf("FAIL M1: got %d want -10\n", r); fail++; } else printf("PASS M1\n"); }
    { int r = run_micro(M2{.a = 7}); if (r != 21) { printf("FAIL M2: got %d want 21\n", r); fail++; } else printf("PASS M2\n"); }
    { int r = run_micro(M3{.a = 3}); if (r != 12) { printf("FAIL M3: got %d want 12\n", r); fail++; } else printf("PASS M3\n"); }
    { int r = run_micro(M4{.a = -5}); if (r != -25) { printf("FAIL M4: got %d want -25\n", r); fail++; } else printf("PASS M4\n"); }
    { int r = run_micro(M5{.a = 7}); if (r != 42) { printf("FAIL M5: got %d want 42\n", r); fail++; } else printf("PASS M5\n"); }
    { int r = run_micro(M6{.a = 3}); if (r != 21) { printf("FAIL M6: got %d want 21\n", r); fail++; } else printf("PASS M6\n"); }
    { int r = run_micro(M7{.a = -5}); if (r != -40) { printf("FAIL M7: got %d want -40\n", r); fail++; } else printf("PASS M7\n"); }
    { int r = run_micro(M8{.a = 7}); if (r != 63) { printf("FAIL M8: got %d want 63\n", r); fail++; } else printf("PASS M8\n"); }
    { int r = run_micro(M9{.a = 3}); if (r != 30) { printf("FAIL M9: got %d want 30\n", r); fail++; } else printf("PASS M9\n"); }
    { int r = run_micro(M10{.a = -5}); if (r != -55) { printf("FAIL M10: got %d want -55\n", r); fail++; } else printf("PASS M10\n"); }
    { int r = run_micro(M11{.a = 7}); if (r != 84) { printf("FAIL M11: got %d want 84\n", r); fail++; } else printf("PASS M11\n"); }
    { int r = run_micro(M12{.a = 3}); if (r != 39) { printf("FAIL M12: got %d want 39\n", r); fail++; } else printf("PASS M12\n"); }
    { int r = run_micro(M13{.a = -5}); if (r != -70) { printf("FAIL M13: got %d want -70\n", r); fail++; } else printf("PASS M13\n"); }
    { int r = run_micro(M14{.a = 7}); if (r != 105) { printf("FAIL M14: got %d want 105\n", r); fail++; } else printf("PASS M14\n"); }
    { int r = run_micro(M15{.a = 3}); if (r != 48) { printf("FAIL M15: got %d want 48\n", r); fail++; } else printf("PASS M15\n"); }
    printf("\n%d passed, %d failed\n", 16 - fail, fail);
    return fail;
}
