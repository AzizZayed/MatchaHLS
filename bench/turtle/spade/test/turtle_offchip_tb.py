#top = turtle::run_turtle_offchip

# Spade/cocotb port of the self-checking main() in
# bench/turtle/intel/turtle_offchip.cpp. The testbench owns the display: a
# synchronous-SRAM model samples addr/we/wdata at each rising edge and
# returns read data the following cycle. The finished display is compared
# against a Python golden model.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from latency import record
from turtle_common import DISP_SIZE, PROG_SIZE, PROGRAMS, dyn_count, reference_disp


async def sram_model(dut, disp):
    clk = dut.clk
    while True:
        await FallingEdge(clk)
        addr = int(dut.disp_addr_o.value)
        we = int(dut.disp_we_o.value)
        wdata = int(dut.disp_wdata_o.value)
        await RisingEdge(clk)
        if we:
            disp[addr] = wdata
        dut.disp_rdata.value = disp[addr]


async def run_prog(dut, prog, disp, timeout=2000):
    clk = dut.clk
    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.disp_rdata.value = 0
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

    model = cocotb.start_soon(sram_model(dut, disp))
    dut.start.value = 1
    exec_cycles = 0
    for i in range(timeout):
        await RisingEdge(clk)
        if dut.done_o.value:
            exec_cycles = i + 1
            break
    assert dut.done_o.value == 1, "timeout waiting for done"
    dut.start.value = 0
    model.kill()
    return exec_cycles


async def run_and_check(dut, name):
    prog = PROGRAMS[name]
    disp = [0] * DISP_SIZE
    cycles = await run_prog(dut, prog, disp)
    record("turtle_offchip", name, cycles, dyn_count(prog), PROG_SIZE)
    exp = reference_disp(prog)
    for addr in range(DISP_SIZE):
        assert disp[addr] == exp[addr], (
            f"{name}: cell ({addr % 32},{addr // 32}): "
            f"expected {exp[addr]}, got {disp[addr]}")


@cocotb.test()
async def square(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    await run_and_check(dut, "square")


@cocotb.test()
async def pen(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    await run_and_check(dut, "pen")


@cocotb.test()
async def retrace(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    await run_and_check(dut, "retrace")


@cocotb.test()
async def wrap(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    await run_and_check(dut, "wrap")
