#top = turtle::run_turtle_onchip

# Spade/cocotb port of the self-checking main() in
# bench/turtle/intel/turtle_onchip.cpp. Instead of spot checks + totals, the
# whole 32x32 display is compared against a Python golden model (which
# subsumes the C checks).

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from latency import record
from turtle_common import DISP_SIZE, PROG_SIZE, PROGRAMS, dyn_count, reference_disp


async def run_prog(dut, prog, timeout=2000):
    clk = dut.clk
    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.disp_we.value = 0
    dut.disp_waddr.value = 0
    dut.disp_wdata.value = 0
    dut.dbg_addr.value = 0
    dut.rst.value = 1
    await FallingEdge(clk)
    await FallingEdge(clk)
    dut.rst.value = 0

    for i, word in enumerate(prog):
        await FallingEdge(clk)
        dut.prog_we.value = 1
        dut.prog_addr.value = i
        dut.prog_raw.value = word
    await FallingEdge(clk)
    dut.prog_we.value = 0

    # Zero the display (the C host hands the kernel a zeroed disp[]).
    for addr in range(DISP_SIZE):
        dut.disp_we.value = 1
        dut.disp_waddr.value = addr
        dut.disp_wdata.value = 0
        await FallingEdge(clk)
    dut.disp_we.value = 0

    dut.start.value = 1
    exec_cycles = 0
    for i in range(timeout):
        await RisingEdge(clk)
        if dut.done_o.value:
            exec_cycles = i + 1
            break
    assert dut.done_o.value == 1, "timeout waiting for done"
    dut.start.value = 0
    return exec_cycles


async def check_disp(dut, name, prog):
    exp = reference_disp(prog)
    for addr in range(DISP_SIZE):
        dut.dbg_addr.value = addr
        await FallingEdge(dut.clk)
        await FallingEdge(dut.clk)
        got = int(dut.dbg_rdata_o.value)
        assert got == exp[addr], (
            f"{name}: cell ({addr % 32},{addr // 32}): "
            f"expected {exp[addr]}, got {got}")


async def run_one(dut, name):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    prog = PROGRAMS[name]
    cycles = await run_prog(dut, prog)
    await check_disp(dut, name, prog)
    record("turtle_onchip", name, cycles, dyn_count(prog), PROG_SIZE + DISP_SIZE)


@cocotb.test()
async def square(dut):
    await run_one(dut, "square")


@cocotb.test()
async def pen(dut):
    await run_one(dut, "pen")


@cocotb.test()
async def retrace(dut):
    await run_one(dut, "retrace")


@cocotb.test()
async def wrap(dut):
    await run_one(dut, "wrap")
