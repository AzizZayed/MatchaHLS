#top = ledger::run_ledger

# Spade/cocotb port of the self-checking main() in bench/ledger/intel/ledger.cpp.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from latency import record

PROG_SIZE = 32
NACCT = 16
TAGS = {"deposit": 0, "withdraw": 1, "transfer": 2, "interest": 3}


def _enc(tag, f1, f2, amt):
    return TAGS[tag] | ((f1 & 0xF) << 2) | ((f2 & 0xF) << 6) | ((amt & 0xFFFFFFFF) << 10)


def deposit(acct, amt):
    return _enc("deposit", acct, 0, amt)


def withdraw(acct, amt):
    return _enc("withdraw", acct, 0, amt)


def transfer(src, dst, amt):
    return _enc("transfer", src, dst, amt)


def interest(acct, rate_bp):
    return _enc("interest", acct, 0, rate_bp)


def to_signed32(v):
    v = int(v)
    return v - (1 << 32) if v >= (1 << 31) else v


PROG = [
    deposit(0, 100), deposit(1, 200), deposit(2, 300), deposit(3, 50),
    deposit(4, 400), deposit(5, 500),
    transfer(0, 1, 30), withdraw(2, 100), interest(1, 500),
    withdraw(3, 80),                      # REFUSED: 50 < 80
    deposit(6, 600), transfer(4, 5, 100), interest(2, 1000), withdraw(5, 50),
    deposit(7, 700), transfer(6, 7, 200),
    withdraw(4, 1000),                    # REFUSED: 300 < 1000
    deposit(8, 800), interest(8, 250), transfer(8, 9, 300), withdraw(9, 300),
    deposit(10, 1000), withdraw(10, 400), interest(10, 100),
    transfer(10, 11, 606),
    deposit(12, 120), withdraw(12, 100),
    transfer(12, 13, 50),                 # REFUSED: 20 < 50
    deposit(14, 140), interest(14, 10000), withdraw(14, 80),
    deposit(15, 150),
]
assert len(PROG) == PROG_SIZE

EXPECT = [70, 241, 220, 50, 300, 550, 400, 900,
          520, 0, 0, 606, 20, 0, 200, 150]


@cocotb.test()
async def ledger_test(dut):
    clk = dut.clk
    await cocotb.start(Clock(clk, period=10, units="ns").start())

    dut.start.value = 0
    dut.prog_we.value = 0
    dut.prog_addr.value = 0
    dut.prog_raw.value = 0
    dut.dbg_addr.value = 0
    dut.rst.value = 1
    await FallingEdge(clk)
    await FallingEdge(clk)
    dut.rst.value = 0

    for i, word in enumerate(PROG):
        await FallingEdge(clk)
        dut.prog_we.value = 1
        dut.prog_addr.value = i
        dut.prog_raw.value = word
    await FallingEdge(clk)
    dut.prog_we.value = 0
    dut.start.value = 1

    exec_cycles = 0
    for i in range(1000):
        await RisingEdge(clk)
        if dut.done_o.value:
            exec_cycles = i + 1
            break
    assert dut.done_o.value == 1, "timeout waiting for done"
    dut.start.value = 0
    record("ledger", "batch", exec_cycles, PROG_SIZE, PROG_SIZE)

    for acct, exp in enumerate(EXPECT):
        dut.dbg_addr.value = acct
        await FallingEdge(clk)
        await FallingEdge(clk)
        got = to_signed32(dut.dbg_rdata_o.value)
        assert got == exp, f"a{acct}: expected {exp}, got {got}"
