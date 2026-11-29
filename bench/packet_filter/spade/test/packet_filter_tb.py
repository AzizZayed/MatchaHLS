#top = packet_filter::run_packet_filter

# Spade/cocotb port of the self-checking main() in
# bench/packet_filter/intel/packet_filter.cpp.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

from latency import record

STREAM_SIZE = 32
SYN, ACK = 1, 2
TAGS = {"tcp": 0, "udp": 1, "icmp": 2, "arp": 3}


def _enc(tag, src, dst, f1=0, f2=0, f3=0, f4=0):
    w = TAGS[tag]
    w |= (src & 0xFFFFFFFF) << 2
    w |= (dst & 0xFFFFFFFF) << 34
    w |= (f1 & 0xFFFFFFFF) << 66
    w |= (f2 & 0xFFFFFFFF) << 98
    w |= (f3 & 0xFFFFFFFF) << 130
    w |= (f4 & 0xFFFFFFFF) << 162
    return w


def tcp(src, dst, sport, dport, length, flags):
    return _enc("tcp", src, dst, sport, dport, length, flags)


def udp(src, dst, sport, dport, length):
    return _enc("udp", src, dst, sport, dport, length)


def icmp(src, dst, ty, length):
    return _enc("icmp", src, dst, ty, length)


def arp(sip, tip):
    return _enc("arp", sip, tip)


STREAM = [
    tcp(1, 2, 1000, 80, 500, SYN),         # 0  web SYN        accept
    tcp(1, 2, 1001, 23, 40, SYN),          # 1  telnet SYN     drop
    tcp(1, 2, 1002, 22, 40, SYN),          # 2  ssh SYN        drop
    tcp(1, 2, 1003, 22, 60, ACK),          # 3  ssh ACK        accept
    udp(1, 2, 1004, 53, 100),              # 4  DNS            accept
    udp(1, 2, 1005, 123, 80),              # 5  NTP            drop
    icmp(1, 2, 8, 64),                     # 6  ICMP echo      drop
    arp(1, 2),                             # 7  ARP            accept
    tcp(1, 2, 1006, 443, 300, SYN),        # 8  https SYN      accept
    tcp(1, 2, 1007, 23, 40, ACK),          # 9  telnet ACK     drop
    tcp(1, 2, 1008, 80, 200, ACK),         # 10 web ACK        accept
    tcp(1, 2, 1009, 25, 90, SYN),          # 11 smtp SYN       drop
    tcp(1, 2, 1010, 25, 90, ACK),          # 12 smtp ACK       accept
    udp(1, 2, 1011, 53, 60),               # 13 DNS            accept
    udp(1, 2, 1012, 67, 300),              # 14 DHCP           drop
    icmp(1, 2, 0, 64),                     # 15 ICMP reply     drop
    arp(3, 4),                             # 16 ARP            accept
    tcp(1, 2, 1013, 443, 150, ACK),        # 17 https ACK      accept
    tcp(1, 2, 1014, 8080, 70, SYN),        # 18 alt-http SYN   drop
    tcp(1, 2, 1015, 8080, 70, ACK),        # 19 alt-http ACK   accept
    udp(1, 2, 1016, 53, 120),              # 20 DNS            accept
    icmp(1, 2, 3, 32),                     # 21 ICMP unreach   drop
    arp(5, 6),                             # 22 ARP            accept
    tcp(1, 2, 1017, 23, 40, 0),            # 23 telnet no-flag drop
    tcp(1, 2, 1018, 80, 400, 0),           # 24 web no-flag    accept
    udp(1, 2, 1019, 161, 90),              # 25 snmp           drop
    tcp(1, 2, 1020, 443, 500, SYN | ACK),  # 26 https SYN+ACK  accept
    tcp(1, 2, 1021, 22, 80, SYN | ACK),    # 27 ssh SYN+ACK    accept
    icmp(1, 2, 11, 48),                    # 28 ICMP ttl       drop
    arp(7, 8),                             # 29 ARP            accept
    udp(1, 2, 1022, 53, 40),               # 30 DNS            accept
    tcp(1, 2, 1023, 21, 50, SYN),          # 31 ftp SYN        drop
]
assert len(STREAM) == STREAM_SIZE

ACCEPTED = [0, 3, 4, 7, 8, 10, 12, 13, 16, 17, 19, 20, 22, 24, 26, 27, 29, 30]
EXPECT = sum(1 << n for n in ACCEPTED)


@cocotb.test()
async def packet_filter_test(dut):
    clk = dut.clk
    await cocotb.start(Clock(clk, period=10, units="ns").start())

    dut.start.value = 0
    dut.pkt_we.value = 0
    dut.pkt_addr.value = 0
    dut.pkt_raw.value = 0
    dut.rst.value = 1
    await FallingEdge(clk)
    await FallingEdge(clk)
    dut.rst.value = 0

    for i, word in enumerate(STREAM):
        await FallingEdge(clk)
        dut.pkt_we.value = 1
        dut.pkt_addr.value = i
        dut.pkt_raw.value = word
    await FallingEdge(clk)
    dut.pkt_we.value = 0
    dut.start.value = 1

    exec_cycles = 0
    for i in range(500):
        await RisingEdge(clk)
        if dut.done_o.value:
            exec_cycles = i + 1
            break
    assert dut.done_o.value == 1, "timeout waiting for done"

    got = int(dut.verdicts_o.value)
    assert got == EXPECT, f"verdicts: expected {EXPECT:#010x}, got {got:#010x}"
    record("packet_filter", "stream", exec_cycles, STREAM_SIZE, STREAM_SIZE)
