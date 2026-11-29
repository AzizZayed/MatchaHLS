#top = cpu::run_cpu_offchip

# Spade/cocotb port of the self-checking main() in bench/cpu/intel/cpu_offchip.cpp.
# The testbench owns the data memory: a synchronous-SRAM model that samples
# addr/we/wdata at each rising edge and returns read data the following cycle.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from cpu_common import FIB, SUM, SUM_MEM, dyn_count, to_signed16
from latency import record

MEM_SIZE = 1 << 15


async def sram_model(dut, mem):
    clk = dut.clk
    while True:
        await FallingEdge(clk)
        addr = int(dut.mem_addr_o.value)
        we = int(dut.mem_we_o.value)
        wdata = int(dut.mem_wdata_o.value)
        await RisingEdge(clk)
        if we:
            mem[addr] = wdata
        dut.mem_rdata.value = mem[addr]


async def run_prog(dut, prog, mem, timeout=2000):
    clk = dut.clk
    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.mem_rdata.value = 0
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

    model = cocotb.start_soon(sram_model(dut, mem))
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


def signed(v):
    return to_signed16(v & 0xFFFF)


@cocotb.test()
async def fib(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    mem = [0] * MEM_SIZE
    mem[0] = (-1) & 0xFFFF
    cycles = await run_prog(dut, FIB, mem)
    assert signed(mem[0]) == 55, f"FIB: expected 55, got {signed(mem[0])}"
    record("cpu_offchip", "fib", cycles, dyn_count(FIB, {0: -1}), len(FIB))


@cocotb.test()
async def array_sum(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    mem = [0] * MEM_SIZE
    for a, v in SUM_MEM.items():
        mem[a] = v & 0xFFFF
    mem[0] = (-1) & 0xFFFF
    cycles = await run_prog(dut, SUM, mem)
    assert signed(mem[0]) == 42, f"SUM: expected 42, got {signed(mem[0])}"
    record("cpu_offchip", "sum", cycles, dyn_count(SUM, SUM_MEM), len(SUM))
