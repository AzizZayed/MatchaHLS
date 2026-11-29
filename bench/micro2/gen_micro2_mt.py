#!/usr/bin/env python3
"""Autogenerate the COMBINATIONAL `micro2` dispatch benchmark's .mt sources
(ap_ctrl_none / register-free).

An artificial kernel that is *only* a pattern match: a sum type with K variants
`M0..M{K-1}`, each carrying one s32 field `a`, dispatched by a single match whose
arm `i` returns `a*(i+1)`. Sweeping K isolates how dispatch (the mux over K tags)
scales in area and Fmax; sweeping the match-optimizer fan-in N shows the
area/frequency trade of the mux-tree shape.

Identical to benchmark/micro/gen_micro_mt.py except for the Vitis interface:
combinational/register-free (ap_none port=return + ap_ctrl_none port=return)
instead of a handshake control interface (ap_ctrl_hs port=return) -- applied
consistently regardless of optimization level, matching the real reference's
own gen_micro2.py, which applies it to both baseline() and matcha() alike.

Emitted per size K in benchmark/micro2/{,intel/,vitis/}:
  micro<K>.mt          shared, toolchain-neutral sumtype/match source
  intel/micro<K>.mt    + real #include "HLS/hls.h" and `component`
  vitis/micro<K>.mt    + real #pragma HLS INTERFACE lines in the body

Each file carries a self-checking main() (PASS/FAIL, returns fail count) that
doubles as the cosim testbench. Top function is `run_micro` (avoids the SV
reserved word `process`). A trailing `case _ => return 0;` wildcard keeps the
desugared switch's case count matching the reference's own `default:` arm.

Run: python3 benchmark/micro2/gen_micro2_mt.py
"""
import os

MICRO2 = os.path.dirname(os.path.abspath(__file__))
SIZES = [2, 4, 8, 16, 32, 64, 128, 256, 512]


def variant_decls(k):
    return ",\n".join("  M%d { s32 a; }" % i for i in range(k))


def match_arms(k):
    lines = ["      case M%d { a } => return a * %d;" % (i, i + 1) for i in range(k)]
    lines.append("      case _ => return 0;")
    return "\n".join(lines)


# --- test vectors: exercise every variant with a couple of signed values ------
def testbench(k):
    vals = [3, -5, 7]
    cases = [(t, vals[i % len(vals)]) for i, t in enumerate(range(k))]
    lines = ["int main() {", "    int fail = 0;"]
    for t, a in cases:
        exp = a * (t + 1)
        lines.append(
            '    { int r = run_micro(M%d{.a = %d}); '
            'if (r != %d) { printf("FAIL M%d: got %%d want %d\\n", r); fail++; } '
            'else printf("PASS M%d\\n"); }' % (t, a, exp, t, exp, t))
    lines.append('    printf("\\n%%d passed, %%d failed\\n", %d - fail, fail);' % len(cases))
    lines.append("    return fail;")
    lines.append("}")
    return "\n".join(lines)


def gen(k, toolchain):
    head = '#include "HLS/hls.h"\n' if toolchain == "intel" else ""
    comp = "component int" if toolchain == "intel" else "int"
    iface = "" if toolchain != "vitis" else (
        "\n    #pragma HLS INTERFACE ap_none port=op\n"
        "    #pragma HLS INTERFACE ap_none port=return\n"
        "    #pragma HLS INTERFACE ap_ctrl_none port=return")

    return f"""{head}#include <cstdint>
#include <cstdio>

typedef int32_t s32;

sumtype Op {{
{variant_decls(k)},
}};

{comp} run_micro(Op op) {{{iface}
  match (op) {{
{match_arms(k)}
  }}
}}

{testbench(k)}
"""


def main():
    for k in SIZES:
        open(os.path.join(MICRO2, "micro%d.mt" % k), "w").write(gen(k, None))
        for toolchain in ("intel", "vitis"):
            d = os.path.join(MICRO2, toolchain)
            os.makedirs(d, exist_ok=True)
            open(os.path.join(d, "micro%d.mt" % k), "w").write(gen(k, toolchain))
    print("generated %d sizes x 3 (shared + intel + vitis) = %d .mt files" % (len(SIZES), len(SIZES) * 3))


if __name__ == "__main__":
    main()
