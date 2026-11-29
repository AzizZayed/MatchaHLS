#top = calc::run_calc

# Spade/cocotb port of the self-checking main() in bench/calc/intel/calc.cpp.
# Drives the raw (no_mangle) ports directly: a tiny assembler packs each op
# into the uint<36> host encoding (tag[3:0], imm[35:4]) that decode() unpacks.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

PROG_SIZE = 64
TAGS = {name: i for i, name in enumerate(
    ["push", "add", "sub", "mul", "div", "mod", "neg", "dup", "swap", "drop", "halt"])}


def op(name, imm=0):
    return TAGS[name] | ((imm & 0xFFFFFFFF) << 4)


def to_signed32(v):
    v = int(v)
    return v - (1 << 32) if v >= (1 << 31) else v


async def run_prog(dut, ops, timeout=2000):
    clk = dut.clk
    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.rst.value = 1
    await FallingEdge(clk)
    await FallingEdge(clk)
    dut.rst.value = 0

    prog = list(ops) + [op("halt")] * (PROG_SIZE - len(ops))
    for i, word in enumerate(prog):
        await FallingEdge(clk)
        dut.prog_we.value = 1
        dut.prog_addr.value = i
        dut.prog_raw.value = word
    await FallingEdge(clk)
    dut.prog_we.value = 0
    dut.start.value = 1

    exec_cycles = 0
    for i in range(timeout):
        await RisingEdge(clk)
        if dut.done_o.value:
            exec_cycles = i + 1
            break
    assert dut.done_o.value == 1, "timeout waiting for done"
    await FallingEdge(clk)
    return to_signed32(dut.result_o.value), exec_cycles


from latency import record


async def check(dut, name, ops, expect):
    r, cycles = await run_prog(dut, ops)
    assert r == expect, f"{name}: expected {expect}, got {r}"
    record("calc", name, cycles, len(ops), PROG_SIZE)


@cocotb.test()
async def calc_tests(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())

    await check(dut, "(3+4)*5",
                [op("push", 3), op("push", 4), op("add"),
                 op("push", 5), op("mul"), op("halt")], 35)
    await check(dut, "20%3",
                [op("push", 20), op("push", 3), op("mod"), op("halt")], 2)
    await check(dut, "-(7*7)",
                [op("push", 7), op("dup"), op("mul"), op("neg"), op("halt")], -49)
    await check(dut, "swap_drop",
                [op("push", 10), op("push", 2), op("push", 3),
                 op("mul"), op("sub"), op("push", 8),
                 op("swap"), op("drop"), op("halt")], 8)
    await check(dut, "100/7",
                [op("push", 100), op("push", 7), op("div"), op("halt")], 14)
