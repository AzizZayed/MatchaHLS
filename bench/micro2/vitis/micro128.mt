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
  M64 { s32 a; },
  M65 { s32 a; },
  M66 { s32 a; },
  M67 { s32 a; },
  M68 { s32 a; },
  M69 { s32 a; },
  M70 { s32 a; },
  M71 { s32 a; },
  M72 { s32 a; },
  M73 { s32 a; },
  M74 { s32 a; },
  M75 { s32 a; },
  M76 { s32 a; },
  M77 { s32 a; },
  M78 { s32 a; },
  M79 { s32 a; },
  M80 { s32 a; },
  M81 { s32 a; },
  M82 { s32 a; },
  M83 { s32 a; },
  M84 { s32 a; },
  M85 { s32 a; },
  M86 { s32 a; },
  M87 { s32 a; },
  M88 { s32 a; },
  M89 { s32 a; },
  M90 { s32 a; },
  M91 { s32 a; },
  M92 { s32 a; },
  M93 { s32 a; },
  M94 { s32 a; },
  M95 { s32 a; },
  M96 { s32 a; },
  M97 { s32 a; },
  M98 { s32 a; },
  M99 { s32 a; },
  M100 { s32 a; },
  M101 { s32 a; },
  M102 { s32 a; },
  M103 { s32 a; },
  M104 { s32 a; },
  M105 { s32 a; },
  M106 { s32 a; },
  M107 { s32 a; },
  M108 { s32 a; },
  M109 { s32 a; },
  M110 { s32 a; },
  M111 { s32 a; },
  M112 { s32 a; },
  M113 { s32 a; },
  M114 { s32 a; },
  M115 { s32 a; },
  M116 { s32 a; },
  M117 { s32 a; },
  M118 { s32 a; },
  M119 { s32 a; },
  M120 { s32 a; },
  M121 { s32 a; },
  M122 { s32 a; },
  M123 { s32 a; },
  M124 { s32 a; },
  M125 { s32 a; },
  M126 { s32 a; },
  M127 { s32 a; },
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
      case M64 { a } => return a * 65;
      case M65 { a } => return a * 66;
      case M66 { a } => return a * 67;
      case M67 { a } => return a * 68;
      case M68 { a } => return a * 69;
      case M69 { a } => return a * 70;
      case M70 { a } => return a * 71;
      case M71 { a } => return a * 72;
      case M72 { a } => return a * 73;
      case M73 { a } => return a * 74;
      case M74 { a } => return a * 75;
      case M75 { a } => return a * 76;
      case M76 { a } => return a * 77;
      case M77 { a } => return a * 78;
      case M78 { a } => return a * 79;
      case M79 { a } => return a * 80;
      case M80 { a } => return a * 81;
      case M81 { a } => return a * 82;
      case M82 { a } => return a * 83;
      case M83 { a } => return a * 84;
      case M84 { a } => return a * 85;
      case M85 { a } => return a * 86;
      case M86 { a } => return a * 87;
      case M87 { a } => return a * 88;
      case M88 { a } => return a * 89;
      case M89 { a } => return a * 90;
      case M90 { a } => return a * 91;
      case M91 { a } => return a * 92;
      case M92 { a } => return a * 93;
      case M93 { a } => return a * 94;
      case M94 { a } => return a * 95;
      case M95 { a } => return a * 96;
      case M96 { a } => return a * 97;
      case M97 { a } => return a * 98;
      case M98 { a } => return a * 99;
      case M99 { a } => return a * 100;
      case M100 { a } => return a * 101;
      case M101 { a } => return a * 102;
      case M102 { a } => return a * 103;
      case M103 { a } => return a * 104;
      case M104 { a } => return a * 105;
      case M105 { a } => return a * 106;
      case M106 { a } => return a * 107;
      case M107 { a } => return a * 108;
      case M108 { a } => return a * 109;
      case M109 { a } => return a * 110;
      case M110 { a } => return a * 111;
      case M111 { a } => return a * 112;
      case M112 { a } => return a * 113;
      case M113 { a } => return a * 114;
      case M114 { a } => return a * 115;
      case M115 { a } => return a * 116;
      case M116 { a } => return a * 117;
      case M117 { a } => return a * 118;
      case M118 { a } => return a * 119;
      case M119 { a } => return a * 120;
      case M120 { a } => return a * 121;
      case M121 { a } => return a * 122;
      case M122 { a } => return a * 123;
      case M123 { a } => return a * 124;
      case M124 { a } => return a * 125;
      case M125 { a } => return a * 126;
      case M126 { a } => return a * 127;
      case M127 { a } => return a * 128;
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
    { int r = run_micro(M64{.a = -5}); if (r != -325) { printf("FAIL M64: got %d want -325\n", r); fail++; } else printf("PASS M64\n"); }
    { int r = run_micro(M65{.a = 7}); if (r != 462) { printf("FAIL M65: got %d want 462\n", r); fail++; } else printf("PASS M65\n"); }
    { int r = run_micro(M66{.a = 3}); if (r != 201) { printf("FAIL M66: got %d want 201\n", r); fail++; } else printf("PASS M66\n"); }
    { int r = run_micro(M67{.a = -5}); if (r != -340) { printf("FAIL M67: got %d want -340\n", r); fail++; } else printf("PASS M67\n"); }
    { int r = run_micro(M68{.a = 7}); if (r != 483) { printf("FAIL M68: got %d want 483\n", r); fail++; } else printf("PASS M68\n"); }
    { int r = run_micro(M69{.a = 3}); if (r != 210) { printf("FAIL M69: got %d want 210\n", r); fail++; } else printf("PASS M69\n"); }
    { int r = run_micro(M70{.a = -5}); if (r != -355) { printf("FAIL M70: got %d want -355\n", r); fail++; } else printf("PASS M70\n"); }
    { int r = run_micro(M71{.a = 7}); if (r != 504) { printf("FAIL M71: got %d want 504\n", r); fail++; } else printf("PASS M71\n"); }
    { int r = run_micro(M72{.a = 3}); if (r != 219) { printf("FAIL M72: got %d want 219\n", r); fail++; } else printf("PASS M72\n"); }
    { int r = run_micro(M73{.a = -5}); if (r != -370) { printf("FAIL M73: got %d want -370\n", r); fail++; } else printf("PASS M73\n"); }
    { int r = run_micro(M74{.a = 7}); if (r != 525) { printf("FAIL M74: got %d want 525\n", r); fail++; } else printf("PASS M74\n"); }
    { int r = run_micro(M75{.a = 3}); if (r != 228) { printf("FAIL M75: got %d want 228\n", r); fail++; } else printf("PASS M75\n"); }
    { int r = run_micro(M76{.a = -5}); if (r != -385) { printf("FAIL M76: got %d want -385\n", r); fail++; } else printf("PASS M76\n"); }
    { int r = run_micro(M77{.a = 7}); if (r != 546) { printf("FAIL M77: got %d want 546\n", r); fail++; } else printf("PASS M77\n"); }
    { int r = run_micro(M78{.a = 3}); if (r != 237) { printf("FAIL M78: got %d want 237\n", r); fail++; } else printf("PASS M78\n"); }
    { int r = run_micro(M79{.a = -5}); if (r != -400) { printf("FAIL M79: got %d want -400\n", r); fail++; } else printf("PASS M79\n"); }
    { int r = run_micro(M80{.a = 7}); if (r != 567) { printf("FAIL M80: got %d want 567\n", r); fail++; } else printf("PASS M80\n"); }
    { int r = run_micro(M81{.a = 3}); if (r != 246) { printf("FAIL M81: got %d want 246\n", r); fail++; } else printf("PASS M81\n"); }
    { int r = run_micro(M82{.a = -5}); if (r != -415) { printf("FAIL M82: got %d want -415\n", r); fail++; } else printf("PASS M82\n"); }
    { int r = run_micro(M83{.a = 7}); if (r != 588) { printf("FAIL M83: got %d want 588\n", r); fail++; } else printf("PASS M83\n"); }
    { int r = run_micro(M84{.a = 3}); if (r != 255) { printf("FAIL M84: got %d want 255\n", r); fail++; } else printf("PASS M84\n"); }
    { int r = run_micro(M85{.a = -5}); if (r != -430) { printf("FAIL M85: got %d want -430\n", r); fail++; } else printf("PASS M85\n"); }
    { int r = run_micro(M86{.a = 7}); if (r != 609) { printf("FAIL M86: got %d want 609\n", r); fail++; } else printf("PASS M86\n"); }
    { int r = run_micro(M87{.a = 3}); if (r != 264) { printf("FAIL M87: got %d want 264\n", r); fail++; } else printf("PASS M87\n"); }
    { int r = run_micro(M88{.a = -5}); if (r != -445) { printf("FAIL M88: got %d want -445\n", r); fail++; } else printf("PASS M88\n"); }
    { int r = run_micro(M89{.a = 7}); if (r != 630) { printf("FAIL M89: got %d want 630\n", r); fail++; } else printf("PASS M89\n"); }
    { int r = run_micro(M90{.a = 3}); if (r != 273) { printf("FAIL M90: got %d want 273\n", r); fail++; } else printf("PASS M90\n"); }
    { int r = run_micro(M91{.a = -5}); if (r != -460) { printf("FAIL M91: got %d want -460\n", r); fail++; } else printf("PASS M91\n"); }
    { int r = run_micro(M92{.a = 7}); if (r != 651) { printf("FAIL M92: got %d want 651\n", r); fail++; } else printf("PASS M92\n"); }
    { int r = run_micro(M93{.a = 3}); if (r != 282) { printf("FAIL M93: got %d want 282\n", r); fail++; } else printf("PASS M93\n"); }
    { int r = run_micro(M94{.a = -5}); if (r != -475) { printf("FAIL M94: got %d want -475\n", r); fail++; } else printf("PASS M94\n"); }
    { int r = run_micro(M95{.a = 7}); if (r != 672) { printf("FAIL M95: got %d want 672\n", r); fail++; } else printf("PASS M95\n"); }
    { int r = run_micro(M96{.a = 3}); if (r != 291) { printf("FAIL M96: got %d want 291\n", r); fail++; } else printf("PASS M96\n"); }
    { int r = run_micro(M97{.a = -5}); if (r != -490) { printf("FAIL M97: got %d want -490\n", r); fail++; } else printf("PASS M97\n"); }
    { int r = run_micro(M98{.a = 7}); if (r != 693) { printf("FAIL M98: got %d want 693\n", r); fail++; } else printf("PASS M98\n"); }
    { int r = run_micro(M99{.a = 3}); if (r != 300) { printf("FAIL M99: got %d want 300\n", r); fail++; } else printf("PASS M99\n"); }
    { int r = run_micro(M100{.a = -5}); if (r != -505) { printf("FAIL M100: got %d want -505\n", r); fail++; } else printf("PASS M100\n"); }
    { int r = run_micro(M101{.a = 7}); if (r != 714) { printf("FAIL M101: got %d want 714\n", r); fail++; } else printf("PASS M101\n"); }
    { int r = run_micro(M102{.a = 3}); if (r != 309) { printf("FAIL M102: got %d want 309\n", r); fail++; } else printf("PASS M102\n"); }
    { int r = run_micro(M103{.a = -5}); if (r != -520) { printf("FAIL M103: got %d want -520\n", r); fail++; } else printf("PASS M103\n"); }
    { int r = run_micro(M104{.a = 7}); if (r != 735) { printf("FAIL M104: got %d want 735\n", r); fail++; } else printf("PASS M104\n"); }
    { int r = run_micro(M105{.a = 3}); if (r != 318) { printf("FAIL M105: got %d want 318\n", r); fail++; } else printf("PASS M105\n"); }
    { int r = run_micro(M106{.a = -5}); if (r != -535) { printf("FAIL M106: got %d want -535\n", r); fail++; } else printf("PASS M106\n"); }
    { int r = run_micro(M107{.a = 7}); if (r != 756) { printf("FAIL M107: got %d want 756\n", r); fail++; } else printf("PASS M107\n"); }
    { int r = run_micro(M108{.a = 3}); if (r != 327) { printf("FAIL M108: got %d want 327\n", r); fail++; } else printf("PASS M108\n"); }
    { int r = run_micro(M109{.a = -5}); if (r != -550) { printf("FAIL M109: got %d want -550\n", r); fail++; } else printf("PASS M109\n"); }
    { int r = run_micro(M110{.a = 7}); if (r != 777) { printf("FAIL M110: got %d want 777\n", r); fail++; } else printf("PASS M110\n"); }
    { int r = run_micro(M111{.a = 3}); if (r != 336) { printf("FAIL M111: got %d want 336\n", r); fail++; } else printf("PASS M111\n"); }
    { int r = run_micro(M112{.a = -5}); if (r != -565) { printf("FAIL M112: got %d want -565\n", r); fail++; } else printf("PASS M112\n"); }
    { int r = run_micro(M113{.a = 7}); if (r != 798) { printf("FAIL M113: got %d want 798\n", r); fail++; } else printf("PASS M113\n"); }
    { int r = run_micro(M114{.a = 3}); if (r != 345) { printf("FAIL M114: got %d want 345\n", r); fail++; } else printf("PASS M114\n"); }
    { int r = run_micro(M115{.a = -5}); if (r != -580) { printf("FAIL M115: got %d want -580\n", r); fail++; } else printf("PASS M115\n"); }
    { int r = run_micro(M116{.a = 7}); if (r != 819) { printf("FAIL M116: got %d want 819\n", r); fail++; } else printf("PASS M116\n"); }
    { int r = run_micro(M117{.a = 3}); if (r != 354) { printf("FAIL M117: got %d want 354\n", r); fail++; } else printf("PASS M117\n"); }
    { int r = run_micro(M118{.a = -5}); if (r != -595) { printf("FAIL M118: got %d want -595\n", r); fail++; } else printf("PASS M118\n"); }
    { int r = run_micro(M119{.a = 7}); if (r != 840) { printf("FAIL M119: got %d want 840\n", r); fail++; } else printf("PASS M119\n"); }
    { int r = run_micro(M120{.a = 3}); if (r != 363) { printf("FAIL M120: got %d want 363\n", r); fail++; } else printf("PASS M120\n"); }
    { int r = run_micro(M121{.a = -5}); if (r != -610) { printf("FAIL M121: got %d want -610\n", r); fail++; } else printf("PASS M121\n"); }
    { int r = run_micro(M122{.a = 7}); if (r != 861) { printf("FAIL M122: got %d want 861\n", r); fail++; } else printf("PASS M122\n"); }
    { int r = run_micro(M123{.a = 3}); if (r != 372) { printf("FAIL M123: got %d want 372\n", r); fail++; } else printf("PASS M123\n"); }
    { int r = run_micro(M124{.a = -5}); if (r != -625) { printf("FAIL M124: got %d want -625\n", r); fail++; } else printf("PASS M124\n"); }
    { int r = run_micro(M125{.a = 7}); if (r != 882) { printf("FAIL M125: got %d want 882\n", r); fail++; } else printf("PASS M125\n"); }
    { int r = run_micro(M126{.a = 3}); if (r != 381) { printf("FAIL M126: got %d want 381\n", r); fail++; } else printf("PASS M126\n"); }
    { int r = run_micro(M127{.a = -5}); if (r != -640) { printf("FAIL M127: got %d want -640\n", r); fail++; } else printf("PASS M127\n"); }
    printf("\n%d passed, %d failed\n", 128 - fail, fail);
    return fail;
}
