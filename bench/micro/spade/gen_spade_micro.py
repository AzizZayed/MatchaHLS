#!/usr/bin/env python3
"""Autogenerate the Spade port of the `micro` dispatch-scalability benchmark.

Mirrors bench/micro/{intel,vitis}/micro<K>.cpp (the tagged-union + switch
baseline): a sum type `Op` with K variants M0..M{K-1}, each carrying one
int<32> field `a`, dispatched by a single `match` whose arm i returns
`a*(i+1)`. Sweeping K isolates how dispatch (the mux over K tags) scales in
area/Fmax; here it is expressed in Spade's native enum + match, which packs the
tag and payload automatically (no C-ABI union tricks).

Per size K in bench/micro/spade/:
  src/micro<K>.spade   enum Op + entity run_micro<K> (decode tag->Op, dispatch)
  test/micro<K>_tb.py  cocotb testbench driving the raw no_mangle ports
src/main.spade         declares the six modules
test/latency.py        shared latency recorder (copied convention)

Top entity per K is `run_micro<K>` (distinct names so the six #[no_mangle(all)]
modules do not collide in the single generated build/spade.sv). Ports:
  clk: clock, rst: bool, tag: uint<TAGBITS>, a: int<32>, result_o: inv &int<32>
where TAGBITS = ceil(log2 K). Drive tag+a, and one cycle later result_o holds
a*(tag+1) (registered output), truncated to int<32> like the C s32 result.

Run: python3 bench/micro/spade/gen_spade_micro.py
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))   # bench/micro/spade/
SIZES = [2, 4, 8, 16, 32, 64, 128, 256, 512]


def tagbits(k):
    return max(1, (k - 1).bit_length())


# test vectors: exercise every variant with a couple of signed values, exactly
# like the C main() (vals cycle 3, -5, 7 across the arms).
def test_cases(k):
    vals = [3, -5, 7]
    return [(t, vals[t % len(vals)]) for t in range(k)]


def spade_src(k):
    tb = tagbits(k)
    variants = ",\n".join("    M%d{a: int<32>}" % i for i in range(k))
    # decode: explicit arms 0..k-2, wildcard catches the last tag value (k-1);
    # tag is exactly `tb` bits wide so every value maps to a variant.
    dec = "\n".join("        %d => Op::M%d(a)," % (i, i) for i in range(k - 1))
    dec += "\n        _ => Op::M%d(a)," % (k - 1)
    # dispatch: exhaustive over the K variants, arm i returns a*(i+1). `*.` is
    # the width-preserving (wrapping) multiply, so the result stays int<32> and
    # wraps at 32 bits exactly like the C s32 product.
    disp = "\n".join(
        "        Op::M%d(a) => a *. %d," % (i, i + 1) for i in range(k))
    return f"""// micro {k}-arm -- Spade port of bench/micro/intel/micro{k}.cpp
// (tagged-union + switch baseline). A purely dispatch kernel: a sum type Op
// with {k} variants M0..M{k - 1}, each carrying one int<32> field `a`. The host
// drives a tag (uint<{tb}>) and `a`; decode() turns the tag into the enum, and a
// single match dispatches, arm i returning a*(i+1). Output is registered
// (1-cycle), matching the s32 result of the C `component int run_micro`.
//
// Interface (all primitive ports; #[no_mangle(all)] keeps the names for cocotb
// and for Quartus/Vivado):
//   tag       : uint<{tb}> variant selector (0..{k - 1})
//   a         : int<32> payload
//   result_o  : int<32> = a*(tag+1), valid one cycle after tag/a are applied
//   rst       : clears the output register
//
// Sweeping K sweeps the dispatch mux width; the enum packing the HLS optimizer
// does by hand (bit-pack the tagged union) is automatic here.

enum Op {{
{variants},
}}

// Decode the host tag into the sum type (the analog of the C host writing the
// tagged union). tag is {tb} bits so all {k} values are valid variants.
fn decode(tag: uint<{tb}>, a: int<32>) -> Op {{
    match tag {{
{dec}
    }}
}}

#[no_mangle(all)]
entity run_micro{k}(
    clk: clock,
    rst: bool,
    tag: uint<{tb}>,
    a: int<32>,
    result_o: inv &int<32>,
) {{
    let op = decode(tag, a);
    let result: int<32> = match op {{
{disp}
    }};
    reg(clk) result_r: int<32> reset(rst: 0) = result;
    set result_o = &result_r;
}}
"""


def spade_tb(k):
    cases = test_cases(k)
    lines = [
        "#top = micro%d::run_micro%d" % (k, k),
        "",
        "# Spade/cocotb port of the self-checking main() in",
        "# bench/micro/intel/micro%d.cpp. Drives the raw (no_mangle) ports:" % k,
        "# apply tag+a, wait one clock (registered output), check == a*(tag+1).",
        "",
        "import cocotb",
        "from cocotb.clock import Clock",
        "from cocotb.triggers import FallingEdge, RisingEdge",
        "",
        "from latency import record",
        "",
        "",
        "def to_signed32(v):",
        "    v = int(v) & 0xFFFFFFFF",
        "    return v - (1 << 32) if v >= (1 << 31) else v",
        "",
        "",
        "@cocotb.test()",
        "async def dispatch(dut):",
        '    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())',
        "    dut.rst.value = 1",
        "    dut.tag.value = 0",
        "    dut.a.value = 0",
        "    await FallingEdge(dut.clk)",
        "    await FallingEdge(dut.clk)",
        "    dut.rst.value = 0",
        "",
        "    cases = [",
    ]
    for t, a in cases:
        lines.append("        (%d, %d, %d)," % (t, a, a * (t + 1)))
    lines += [
        "    ]",
        "    fails = 0",
        "    for tag, a, want in cases:",
        "        dut.tag.value = tag",
        "        dut.a.value = a & 0xFFFFFFFF",
        "        await RisingEdge(dut.clk)   # register latches result(tag, a)",
        "        await FallingEdge(dut.clk)  # output stable to sample",
        "        got = to_signed32(dut.result_o.value)",
        "        if got != want:",
        '            cocotb.log.error(f"FAIL M{tag}: got {got} want {want}")',
        "            fails += 1",
        "        else:",
        '            cocotb.log.info(f"PASS M{tag}: {a}*{tag + 1} = {got}")',
        '    assert fails == 0, f"{fails} arm(s) failed"',
        "    # 1 registered stage per dispatch; no host-load phase.",
        '    record("micro%d", "dispatch", 1, 1, 0)' % k,
        "",
    ]
    return "\n".join(lines)


LATENCY_PY = '''# Records measured latency per test into build/latency.json (read by
# optimizer/spade_extract.py). For micro the kernel is a single registered
# dispatch stage: exec_cycles = 1, dyn_instrs = 1, no host-load phase.

import json
import os


def record(design, test, exec_cycles, dyn_instrs, load_cycles):
    path = os.path.join(os.path.dirname(__file__), "..", "build", "latency.json")
    data = {}
    if os.path.exists(path):
        with open(path) as f:
            data = json.load(f)
    data.setdefault(design, {})[test] = {
        "exec_cycles": exec_cycles,
        "dyn_instrs": dyn_instrs,
        "load_cycles": load_cycles,
        "avg_ii": round(exec_cycles / dyn_instrs, 3),
    }
    with open(path, "w") as f:
        json.dump(data, f, indent=1)
'''

SWIM_TOML = '''name = "micro_spade"

compiler = {git = "https://gitlab.com/spade-lang/spade.git"}

[simulation]
testbench_dir = "test"
'''

GITIGNORE = "build/\n__pycache__/\n*.vcd\n"


def main():
    src = os.path.join(HERE, "src")
    test = os.path.join(HERE, "test")
    os.makedirs(src, exist_ok=True)
    os.makedirs(test, exist_ok=True)

    open(os.path.join(HERE, "swim.toml"), "w").write(SWIM_TOML)
    open(os.path.join(HERE, ".gitignore"), "w").write(GITIGNORE)
    open(os.path.join(src, "main.spade"), "w").write(
        "\n".join("mod micro%d;" % k for k in SIZES) + "\n")
    open(os.path.join(test, "latency.py"), "w").write(LATENCY_PY)

    for k in SIZES:
        open(os.path.join(src, "micro%d.spade" % k), "w").write(spade_src(k))
        open(os.path.join(test, "micro%d_tb.py" % k), "w").write(spade_tb(k))

    print("generated %d Spade tops: %s" % (
        len(SIZES), ", ".join("run_micro%d (tag uint<%d>)" % (k, tagbits(k))
                              for k in SIZES)))


if __name__ == "__main__":
    main()
