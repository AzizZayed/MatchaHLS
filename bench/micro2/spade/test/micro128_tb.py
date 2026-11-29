#top = micro128::run_micro128

# Spade/cocotb port of the self-checking main() in
# bench/micro/intel/micro128.cpp. Drives the raw (no_mangle) ports:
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
        (32, 7, 231),
        (33, 3, 102),
        (34, -5, -175),
        (35, 7, 252),
        (36, 3, 111),
        (37, -5, -190),
        (38, 7, 273),
        (39, 3, 120),
        (40, -5, -205),
        (41, 7, 294),
        (42, 3, 129),
        (43, -5, -220),
        (44, 7, 315),
        (45, 3, 138),
        (46, -5, -235),
        (47, 7, 336),
        (48, 3, 147),
        (49, -5, -250),
        (50, 7, 357),
        (51, 3, 156),
        (52, -5, -265),
        (53, 7, 378),
        (54, 3, 165),
        (55, -5, -280),
        (56, 7, 399),
        (57, 3, 174),
        (58, -5, -295),
        (59, 7, 420),
        (60, 3, 183),
        (61, -5, -310),
        (62, 7, 441),
        (63, 3, 192),
        (64, -5, -325),
        (65, 7, 462),
        (66, 3, 201),
        (67, -5, -340),
        (68, 7, 483),
        (69, 3, 210),
        (70, -5, -355),
        (71, 7, 504),
        (72, 3, 219),
        (73, -5, -370),
        (74, 7, 525),
        (75, 3, 228),
        (76, -5, -385),
        (77, 7, 546),
        (78, 3, 237),
        (79, -5, -400),
        (80, 7, 567),
        (81, 3, 246),
        (82, -5, -415),
        (83, 7, 588),
        (84, 3, 255),
        (85, -5, -430),
        (86, 7, 609),
        (87, 3, 264),
        (88, -5, -445),
        (89, 7, 630),
        (90, 3, 273),
        (91, -5, -460),
        (92, 7, 651),
        (93, 3, 282),
        (94, -5, -475),
        (95, 7, 672),
        (96, 3, 291),
        (97, -5, -490),
        (98, 7, 693),
        (99, 3, 300),
        (100, -5, -505),
        (101, 7, 714),
        (102, 3, 309),
        (103, -5, -520),
        (104, 7, 735),
        (105, 3, 318),
        (106, -5, -535),
        (107, 7, 756),
        (108, 3, 327),
        (109, -5, -550),
        (110, 7, 777),
        (111, 3, 336),
        (112, -5, -565),
        (113, 7, 798),
        (114, 3, 345),
        (115, -5, -580),
        (116, 7, 819),
        (117, 3, 354),
        (118, -5, -595),
        (119, 7, 840),
        (120, 3, 363),
        (121, -5, -610),
        (122, 7, 861),
        (123, 3, 372),
        (124, -5, -625),
        (125, 7, 882),
        (126, 3, 381),
        (127, -5, -640),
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
    record("micro128", "dispatch", 1, 1, 0)
