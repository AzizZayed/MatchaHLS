# Shared programs + reference model for the Spade turtle testbenches.
# Mirrors the test programs and semantics of bench/turtle/intel/turtle_*.cpp.

PROG_SIZE = 128
DISP_W, DISP_H = 32, 32
DISP_SIZE = DISP_W * DISP_H

TAGS = {name: i for i, name in enumerate(
    ["fwd", "turn", "penup", "pendown", "home", "halt"])}
DX = [1, 0, -1, 0]
DY = [0, 1, 0, -1]


def cmd(name):
    return TAGS[name]


def pad(prog):
    return list(prog) + [cmd("halt")] * (PROG_SIZE - len(prog))


def dyn_count(prog):
    """Commands executed (no branches: everything up to and incl. HALT)."""
    return prog.index(TAGS["halt"]) + 1


def reference_disp(prog):
    """Golden model: run the command list exactly like the C kernel."""
    disp = [0] * DISP_SIZE
    x = y = heading = 0
    pen = True
    for c in prog:
        if c == TAGS["fwd"]:
            x = (x + DX[heading]) & (DISP_W - 1)
            y = (y + DY[heading]) & (DISP_H - 1)
            if pen:
                disp[y * DISP_W + x] = (disp[y * DISP_W + x] + 1) & 0xFF
        elif c == TAGS["turn"]:
            heading = (heading + 1) & 3
        elif c == TAGS["penup"]:
            pen = False
        elif c == TAGS["pendown"]:
            pen = True
        elif c == TAGS["home"]:
            x = y = heading = 0
        elif c == TAGS["halt"]:
            break
    return disp


def square_prog():
    # A 4x4 square: four sides of 4 FWDs, turning at each corner.
    p = []
    for _ in range(4):
        p += [cmd("fwd")] * 4
        p.append(cmd("turn"))
    p.append(cmd("halt"))
    return pad(p)


def pen_prog():
    # Pen control: draw 3, lift, move 3, drop, draw 3.
    p = [cmd("fwd")] * 3 + [cmd("penup")]
    p += [cmd("fwd")] * 3 + [cmd("pendown")]
    p += [cmd("fwd")] * 3 + [cmd("halt")]
    return pad(p)


def retrace_prog():
    # Walk 2 out, turn 180, walk 2 back, HOME, 1 forward.
    p = [cmd("fwd"), cmd("fwd"), cmd("turn"), cmd("turn"),
         cmd("fwd"), cmd("fwd"), cmd("home"), cmd("fwd"), cmd("halt")]
    return pad(p)


def wrap_prog():
    # From (0,0) turn 180 and step, landing on (31,0).
    p = [cmd("turn"), cmd("turn"), cmd("fwd"), cmd("halt")]
    return pad(p)


PROGRAMS = {
    "square": square_prog(),
    "pen": pen_prog(),
    "retrace": retrace_prog(),
    "wrap": wrap_prog(),
}
