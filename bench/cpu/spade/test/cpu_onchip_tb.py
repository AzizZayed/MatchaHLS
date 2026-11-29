#top = cpu::run_cpu_onchip

# Spade/cocotb port of the self-checking main() in bench/cpu/intel/cpu_onchip.cpp.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from cpu_common import FIB, SUM, SUM_MEM, dyn_count, to_signed16
from latency import record


async def run_prog(dut, prog, mem_init, timeout=2000):
    clk = dut.clk
    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.dmem_we.value = 0
    dut.dmem_waddr.value = 0
    dut.dmem_wdata.value = 0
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

    # The C host hands the kernel a fully initialised mem[]; here the
    # testbench host-loads every dmem cell it cares about (zeroes included,
    # since power-up contents are undefined).
    for addr, val in mem_init.items():
        dut.dmem_we.value = 1
        dut.dmem_waddr.value = addr
        dut.dmem_wdata.value = val & 0xFFFF
        await FallingEdge(clk)
    dut.dmem_we.value = 0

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


async def read_dmem(dut, addr):
    dut.dbg_addr.value = addr
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    return to_signed16(dut.dbg_rdata_o.value)


@cocotb.test()
async def fib(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    cycles = await run_prog(dut, FIB, {0: -1})
    r = await read_dmem(dut, 0)
    assert r == 55, f"FIB: expected 55, got {r}"
    record("cpu_onchip", "fib", cycles, dyn_count(FIB, {0: -1}), len(FIB) + 1)


@cocotb.test()
async def array_sum(dut):
    await cocotb.start(Clock(dut.clk, period=10, units="ns").start())
    mem = dict(SUM_MEM)
    mem[0] = -1
    cycles = await run_prog(dut, SUM, mem)
    r = await read_dmem(dut, 0)
    assert r == 42, f"SUM: expected 42, got {r}"
    record("cpu_onchip", "sum", cycles, dyn_count(SUM, mem), len(SUM) + len(mem))
