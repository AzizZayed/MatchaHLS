# Shared assembler + test programs for the Spade cpu testbenches.
# Mirrors the Instr:: factory functions in bench/cpu/intel/cpu_*.cpp.

PROG_SIZE = 64

TAGS = {name: i for i, name in enumerate(
    ["add", "sub", "mul", "and", "or", "xor", "shl", "shr", "sar",
     "li", "load", "store", "beq", "bne", "jmp", "halt"])}


def _enc(tag, f1=0, f2=0, imm8=0):
    return TAGS[tag] | ((f1 & 0xF) << 4) | ((f2 & 0xF) << 8) | ((imm8 & 0xFF) << 12)


def add(rd, rs1, rs2):
    return _enc("add", rd, rs1, rs2)


def sub(rd, rs1, rs2):
    return _enc("sub", rd, rs1, rs2)


def li(rd, imm):
    return _enc("li", rd, 0, imm)


def load(rd, rs, offset):
    return _enc("load", rd, rs, offset)


def store(rs_val, rs_addr, offset):
    return _enc("store", rs_val, rs_addr, offset)


def beq(rs1, rs2, target):
    return _enc("beq", rs1, rs2, target)


def bne(rs1, rs2, target):
    return _enc("bne", rs1, rs2, target)


def jmp(target):
    return TAGS["jmp"] | ((target & 0xFFFF) << 4)


def halt():
    return TAGS["halt"]


def pad(prog):
    return list(prog) + [halt()] * (PROG_SIZE - len(prog))


def to_signed16(v):
    v = int(v)
    return v - (1 << 16) if v >= (1 << 15) else v


def dyn_count(prog, mem_init, max_steps=100000):
    """Count dynamically executed instructions (reference interpreter)."""
    regs = [0] * 16
    mem = dict(mem_init)
    pc = 0
    n = 0
    for _ in range(max_steps):
        w = prog[pc]
        tag, f1, f2 = w & 0xF, (w >> 4) & 0xF, (w >> 8) & 0xF
        imm8 = (((w >> 12) & 0xFF) ^ 0x80) - 0x80  # sign-extend 8-bit field
        n += 1
        next_pc = pc + 1
        name = [k for k, v in TAGS.items() if v == tag][0]
        if name in ("add", "sub", "mul", "and", "or", "xor"):
            f3 = (w >> 12) & 0xF
            a, b = regs[f2], regs[f3]
            r = {"add": a + b, "sub": a - b, "mul": a * b,
                 "and": a & b, "or": a | b, "xor": a ^ b}[name]
            regs[f1] = to_signed16(r & 0xFFFF)
        elif name == "li":
            regs[f1] = imm8
        elif name == "load":
            regs[f1] = mem.get(regs[f2] + imm8, 0)
        elif name == "store":
            mem[regs[f2] + imm8] = regs[f1]
        elif name == "beq":
            if regs[f1] == regs[f2]:
                next_pc = (w >> 12) & 0xFF
        elif name == "bne":
            if regs[f1] != regs[f2]:
                next_pc = (w >> 12) & 0xFF
        elif name == "jmp":
            next_pc = (w >> 4) & 0xFFFF
        elif name == "halt":
            return n
        pc = next_pc
    raise RuntimeError("reference interpreter did not halt")


# Test 1: iterative Fibonacci, fib(10) = 55, result stored to mem[0].
FIB = pad([
    li(1, 0), li(2, 1), li(3, 10), li(4, 0), li(5, 1),
    beq(3, 4, 11),
    add(6, 1, 2), add(1, 2, 4), add(2, 6, 4), sub(3, 3, 5),
    jmp(5),
    store(1, 4, 0),
    halt(),
])

# Test 2: sum mem[100..104] = 3+7+11+19+2 = 42, result stored to mem[0].
SUM = pad([
    li(1, 100), li(2, 5), li(3, 0), li(4, 0), li(5, 1),
    load(6, 1, 0), add(3, 3, 6), add(1, 1, 5), sub(2, 2, 5),
    bne(2, 4, 5),
    store(3, 4, 0),
    halt(),
])
SUM_MEM = {100: 3, 101: 7, 102: 11, 103: 19, 104: 2}
