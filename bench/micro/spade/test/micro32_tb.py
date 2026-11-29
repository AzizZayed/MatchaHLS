#top = micro32::run_micro32

# Spade/cocotb port of the self-checking main() in
# bench/micro/intel/micro32.cpp. Drives the raw (no_mangle) ports:
# apply tag+a, wait one clock (registered output), check == a*(tag+1).

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from latency import record


def to_signed32(v):
    v = int(v) & 0xFFFFFFFF
    return v - (1 << 32) if v >= (1 << 31) else v


@cocotb.test()
async def dispatch(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    dut.rst.value = 1
    dut.tag.value = 0
    dut.a.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0

    cases = [
        (0, 3, 3),
        (1, -5, -10),
        (2, 7, 21),
        (3, 3, 12),
        (4, -5, -25),
        (5, 7, 42),
        (6, 3, 21),
        (7, -5, -40),
        (8, 7, 63),
        (9, 3, 30),
        (10, -5, -55),
        (11, 7, 84),
        (12, 3, 39),
        (13, -5, -70),
        (14, 7, 105),
        (15, 3, 48),
        (16, -5, -85),
        (17, 7, 126),
        (18, 3, 57),
        (19, -5, -100),
        (20, 7, 147),
        (21, 3, 66),
        (22, -5, -115),
        (23, 7, 168),
        (24, 3, 75),
        (25, -5, -130),
        (26, 7, 189),
        (27, 3, 84),
        (28, -5, -145),
        (29, 7, 210),
        (30, 3, 93),
        (31, -5, -160),
    ]
    fails = 0
    for tag, a, want in cases:
        dut.tag.value = tag
        dut.a.value = a & 0xFFFFFFFF
        await RisingEdge(dut.clk)   # register latches result(tag, a)
        await FallingEdge(dut.clk)  # output stable to sample
        got = to_signed32(dut.result_o.value)
        if got != want:
            cocotb.log.error(f"FAIL M{tag}: got {got} want {want}")
            fails += 1
        else:
            cocotb.log.info(f"PASS M{tag}: {a}*{tag + 1} = {got}")
    assert fails == 0, f"{fails} arm(s) failed"
    # 1 registered stage per dispatch; no host-load phase.
    record("micro32", "dispatch", 1, 1, 0)
