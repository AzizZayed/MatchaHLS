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
  M16 { s32 a; },
  M17 { s32 a; },
  M18 { s32 a; },
  M19 { s32 a; },
  M20 { s32 a; },
  M21 { s32 a; },
  M22 { s32 a; },
  M23 { s32 a; },
  M24 { s32 a; },
  M25 { s32 a; },
  M26 { s32 a; },
  M27 { s32 a; },
  M28 { s32 a; },
  M29 { s32 a; },
  M30 { s32 a; },
  M31 { s32 a; },
  M32 { s32 a; },
  M33 { s32 a; },
  M34 { s32 a; },
  M35 { s32 a; },
  M36 { s32 a; },
  M37 { s32 a; },
  M38 { s32 a; },
  M39 { s32 a; },
  M40 { s32 a; },
  M41 { s32 a; },
  M42 { s32 a; },
  M43 { s32 a; },
  M44 { s32 a; },
  M45 { s32 a; },
  M46 { s32 a; },
  M47 { s32 a; },
  M48 { s32 a; },
  M49 { s32 a; },
  M50 { s32 a; },
  M51 { s32 a; },
  M52 { s32 a; },
  M53 { s32 a; },
  M54 { s32 a; },
  M55 { s32 a; },
  M56 { s32 a; },
  M57 { s32 a; },
  M58 { s32 a; },
  M59 { s32 a; },
  M60 { s32 a; },
  M61 { s32 a; },
  M62 { s32 a; },
  M63 { s32 a; },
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
      case M16 { a } => return a * 17;
      case M17 { a } => return a * 18;
      case M18 { a } => return a * 19;
      case M19 { a } => return a * 20;
      case M20 { a } => return a * 21;
      case M21 { a } => return a * 22;
      case M22 { a } => return a * 23;
      case M23 { a } => return a * 24;
      case M24 { a } => return a * 25;
      case M25 { a } => return a * 26;
      case M26 { a } => return a * 27;
      case M27 { a } => return a * 28;
      case M28 { a } => return a * 29;
      case M29 { a } => return a * 30;
      case M30 { a } => return a * 31;
      case M31 { a } => return a * 32;
      case M32 { a } => return a * 33;
      case M33 { a } => return a * 34;
      case M34 { a } => return a * 35;
      case M35 { a } => return a * 36;
      case M36 { a } => return a * 37;
      case M37 { a } => return a * 38;
      case M38 { a } => return a * 39;
      case M39 { a } => return a * 40;
      case M40 { a } => return a * 41;
      case M41 { a } => return a * 42;
      case M42 { a } => return a * 43;
      case M43 { a } => return a * 44;
      case M44 { a } => return a * 45;
      case M45 { a } => return a * 46;
      case M46 { a } => return a * 47;
      case M47 { a } => return a * 48;
      case M48 { a } => return a * 49;
      case M49 { a } => return a * 50;
      case M50 { a } => return a * 51;
      case M51 { a } => return a * 52;
      case M52 { a } => return a * 53;
      case M53 { a } => return a * 54;
      case M54 { a } => return a * 55;
      case M55 { a } => return a * 56;
      case M56 { a } => return a * 57;
      case M57 { a } => return a * 58;
      case M58 { a } => return a * 59;
      case M59 { a } => return a * 60;
      case M60 { a } => return a * 61;
      case M61 { a } => return a * 62;
      case M62 { a } => return a * 63;
      case M63 { a } => return a * 64;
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
    { int r = run_micro(M16{.a = -5}); if (r != -85) { printf("FAIL M16: got %d want -85\n", r); fail++; } else printf("PASS M16\n"); }
    { int r = run_micro(M17{.a = 7}); if (r != 126) { printf("FAIL M17: got %d want 126\n", r); fail++; } else printf("PASS M17\n"); }
    { int r = run_micro(M18{.a = 3}); if (r != 57) { printf("FAIL M18: got %d want 57\n", r); fail++; } else printf("PASS M18\n"); }
    { int r = run_micro(M19{.a = -5}); if (r != -100) { printf("FAIL M19: got %d want -100\n", r); fail++; } else printf("PASS M19\n"); }
    { int r = run_micro(M20{.a = 7}); if (r != 147) { printf("FAIL M20: got %d want 147\n", r); fail++; } else printf("PASS M20\n"); }
    { int r = run_micro(M21{.a = 3}); if (r != 66) { printf("FAIL M21: got %d want 66\n", r); fail++; } else printf("PASS M21\n"); }
    { int r = run_micro(M22{.a = -5}); if (r != -115) { printf("FAIL M22: got %d want -115\n", r); fail++; } else printf("PASS M22\n"); }
    { int r = run_micro(M23{.a = 7}); if (r != 168) { printf("FAIL M23: got %d want 168\n", r); fail++; } else printf("PASS M23\n"); }
    { int r = run_micro(M24{.a = 3}); if (r != 75) { printf("FAIL M24: got %d want 75\n", r); fail++; } else printf("PASS M24\n"); }
    { int r = run_micro(M25{.a = -5}); if (r != -130) { printf("FAIL M25: got %d want -130\n", r); fail++; } else printf("PASS M25\n"); }
    { int r = run_micro(M26{.a = 7}); if (r != 189) { printf("FAIL M26: got %d want 189\n", r); fail++; } else printf("PASS M26\n"); }
    { int r = run_micro(M27{.a = 3}); if (r != 84) { printf("FAIL M27: got %d want 84\n", r); fail++; } else printf("PASS M27\n"); }
    { int r = run_micro(M28{.a = -5}); if (r != -145) { printf("FAIL M28: got %d want -145\n", r); fail++; } else printf("PASS M28\n"); }
    { int r = run_micro(M29{.a = 7}); if (r != 210) { printf("FAIL M29: got %d want 210\n", r); fail++; } else printf("PASS M29\n"); }
    { int r = run_micro(M30{.a = 3}); if (r != 93) { printf("FAIL M30: got %d want 93\n", r); fail++; } else printf("PASS M30\n"); }
    { int r = run_micro(M31{.a = -5}); if (r != -160) { printf("FAIL M31: got %d want -160\n", r); fail++; } else printf("PASS M31\n"); }
    { int r = run_micro(M32{.a = 7}); if (r != 231) { printf("FAIL M32: got %d want 231\n", r); fail++; } else printf("PASS M32\n"); }
    { int r = run_micro(M33{.a = 3}); if (r != 102) { printf("FAIL M33: got %d want 102\n", r); fail++; } else printf("PASS M33\n"); }
    { int r = run_micro(M34{.a = -5}); if (r != -175) { printf("FAIL M34: got %d want -175\n", r); fail++; } else printf("PASS M34\n"); }
    { int r = run_micro(M35{.a = 7}); if (r != 252) { printf("FAIL M35: got %d want 252\n", r); fail++; } else printf("PASS M35\n"); }
    { int r = run_micro(M36{.a = 3}); if (r != 111) { printf("FAIL M36: got %d want 111\n", r); fail++; } else printf("PASS M36\n"); }
    { int r = run_micro(M37{.a = -5}); if (r != -190) { printf("FAIL M37: got %d want -190\n", r); fail++; } else printf("PASS M37\n"); }
    { int r = run_micro(M38{.a = 7}); if (r != 273) { printf("FAIL M38: got %d want 273\n", r); fail++; } else printf("PASS M38\n"); }
    { int r = run_micro(M39{.a = 3}); if (r != 120) { printf("FAIL M39: got %d want 120\n", r); fail++; } else printf("PASS M39\n"); }
    { int r = run_micro(M40{.a = -5}); if (r != -205) { printf("FAIL M40: got %d want -205\n", r); fail++; } else printf("PASS M40\n"); }
    { int r = run_micro(M41{.a = 7}); if (r != 294) { printf("FAIL M41: got %d want 294\n", r); fail++; } else printf("PASS M41\n"); }
    { int r = run_micro(M42{.a = 3}); if (r != 129) { printf("FAIL M42: got %d want 129\n", r); fail++; } else printf("PASS M42\n"); }
    { int r = run_micro(M43{.a = -5}); if (r != -220) { printf("FAIL M43: got %d want -220\n", r); fail++; } else printf("PASS M43\n"); }
    { int r = run_micro(M44{.a = 7}); if (r != 315) { printf("FAIL M44: got %d want 315\n", r); fail++; } else printf("PASS M44\n"); }
    { int r = run_micro(M45{.a = 3}); if (r != 138) { printf("FAIL M45: got %d want 138\n", r); fail++; } else printf("PASS M45\n"); }
    { int r = run_micro(M46{.a = -5}); if (r != -235) { printf("FAIL M46: got %d want -235\n", r); fail++; } else printf("PASS M46\n"); }
    { int r = run_micro(M47{.a = 7}); if (r != 336) { printf("FAIL M47: got %d want 336\n", r); fail++; } else printf("PASS M47\n"); }
    { int r = run_micro(M48{.a = 3}); if (r != 147) { printf("FAIL M48: got %d want 147\n", r); fail++; } else printf("PASS M48\n"); }
    { int r = run_micro(M49{.a = -5}); if (r != -250) { printf("FAIL M49: got %d want -250\n", r); fail++; } else printf("PASS M49\n"); }
    { int r = run_micro(M50{.a = 7}); if (r != 357) { printf("FAIL M50: got %d want 357\n", r); fail++; } else printf("PASS M50\n"); }
    { int r = run_micro(M51{.a = 3}); if (r != 156) { printf("FAIL M51: got %d want 156\n", r); fail++; } else printf("PASS M51\n"); }
    { int r = run_micro(M52{.a = -5}); if (r != -265) { printf("FAIL M52: got %d want -265\n", r); fail++; } else printf("PASS M52\n"); }
    { int r = run_micro(M53{.a = 7}); if (r != 378) { printf("FAIL M53: got %d want 378\n", r); fail++; } else printf("PASS M53\n"); }
    { int r = run_micro(M54{.a = 3}); if (r != 165) { printf("FAIL M54: got %d want 165\n", r); fail++; } else printf("PASS M54\n"); }
    { int r = run_micro(M55{.a = -5}); if (r != -280) { printf("FAIL M55: got %d want -280\n", r); fail++; } else printf("PASS M55\n"); }
    { int r = run_micro(M56{.a = 7}); if (r != 399) { printf("FAIL M56: got %d want 399\n", r); fail++; } else printf("PASS M56\n"); }
    { int r = run_micro(M57{.a = 3}); if (r != 174) { printf("FAIL M57: got %d want 174\n", r); fail++; } else printf("PASS M57\n"); }
    { int r = run_micro(M58{.a = -5}); if (r != -295) { printf("FAIL M58: got %d want -295\n", r); fail++; } else printf("PASS M58\n"); }
    { int r = run_micro(M59{.a = 7}); if (r != 420) { printf("FAIL M59: got %d want 420\n", r); fail++; } else printf("PASS M59\n"); }
    { int r = run_micro(M60{.a = 3}); if (r != 183) { printf("FAIL M60: got %d want 183\n", r); fail++; } else printf("PASS M60\n"); }
    { int r = run_micro(M61{.a = -5}); if (r != -310) { printf("FAIL M61: got %d want -310\n", r); fail++; } else printf("PASS M61\n"); }
    { int r = run_micro(M62{.a = 7}); if (r != 441) { printf("FAIL M62: got %d want 441\n", r); fail++; } else printf("PASS M62\n"); }
    { int r = run_micro(M63{.a = 3}); if (r != 192) { printf("FAIL M63: got %d want 192\n", r); fail++; } else printf("PASS M63\n"); }
    printf("\n%d passed, %d failed\n", 64 - fail, fail);
    return fail;
}
