#!/usr/bin/env python3
"""Run asmFiles/ programs on the RTL and compare final RAM with a reference model.

    python3 testbench/run_tests.py                 # every program
    python3 testbench/run_tests.py par fib         # only these
    python3 testbench/run_tests.py --fuzz 500      # random hazard / coherence stress

Needs Verilator. Includes a tiny assembler for the syntax used in asmFiles/.
"""
import random
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WORDS = 16384
# Not self-checking programs: snippets without halt, or written for one core only.
SKIP = {"subroutine_crc", "subroutine_div", "subroutine_mm",
        "search",   # data overlaps core 1's entry point 0x200
        "dectest"}  # never halts: nested call clobbers ra
M32 = 0xFFFFFFFF

ABI = ("zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5 a6 a7 "
       "s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6").split()
REGS = {name: i for i, name in enumerate(ABI)}
REGS.update({f"x{i}": i for i in range(32)})
REGS.update({str(i): i for i in range(32)})
REGS["fp"] = 8

# mnemonic: (funct3, funct7)
R_OPS = {"add": (0, 0), "sub": (0, 32), "sll": (1, 0), "slt": (2, 0), "sltu": (3, 0),
         "xor": (4, 0), "srl": (5, 0), "sra": (5, 32), "or": (6, 0), "and": (7, 0)}
I_OPS = {"addi": 0, "slti": 2, "sltiu": 3, "xori": 4, "ori": 6, "andi": 7}
SH_OPS = {"slli": (1, 0), "srli": (5, 0), "srai": (5, 32)}
B_OPS = {"beq": 0, "bne": 1, "blt": 4, "bge": 5, "bltu": 6, "bgeu": 7}


def reg(s):
    return REGS[s.lstrip("$").lower()]


def size_of(op, args, labels):
    if op in ("push", "pop"):
        return 8
    if op == "li":  # labels may be forward references: always reserve lui+addi
        return 4 if is_small(args[1]) else 8
    return 4


def is_small(s):
    return re.fullmatch(r"-?(0x[0-9a-fA-F]+|\d+)", s) is not None and -2048 <= int(s, 0) < 2048


def value(s, labels):
    if s in labels:
        return labels[s]
    return int(s, 0)


def parse(path):
    for line in path.read_text().splitlines():
        line = re.split(r"#|//", line)[0].strip()
        while True:
            m = re.match(r"([A-Za-z_]\w*):\s*(.*)", line)
            if not m:
                break
            yield "label", m.group(1)
            line = m.group(2)
        if line:
            op, _, rest = line.partition(" ")
            yield op.lower(), [a.strip() for a in rest.split(",") if a.strip()]


def assemble(path):
    items = list(parse(path))
    labels, pc = {}, 0
    for op, args in items:
        if op == "label":
            labels[args] = pc
        elif op == "org":
            pc = int(args[0], 0)
        else:
            pc += size_of(op, args, labels)

    mem, pc = [0] * WORDS, 0

    def emit(word):
        nonlocal pc
        mem[pc // 4] = word & M32
        pc += 4

    def i_type(opc, rd, f3, rs1, imm):
        # like the course assembler, oversized immediates are truncated to 12 bits
        emit((imm & 0xFFF) << 20 | rs1 << 15 | f3 << 12 | rd << 7 | opc)

    def s_type(rs2, rs1, imm):
        emit((imm >> 5 & 0x7F) << 25 | rs2 << 20 | rs1 << 15 | 2 << 12 | (imm & 31) << 7 | 0x23)

    def mem_operand(s):
        m = re.match(r"(.*)\((.*)\)", s)
        return value(m.group(1) or "0", labels), reg(m.group(2))

    def jal(rd, target):
        off = value(target, labels) - pc
        emit((off >> 20 & 1) << 31 | (off >> 1 & 0x3FF) << 21 | (off >> 11 & 1) << 20
             | (off >> 12 & 0xFF) << 12 | rd << 7 | 0x6F)

    for op, a in items:
        if op == "label":
            continue
        if op == "org":
            pc = int(a[0], 0)
        elif op == "cfw":
            emit(value(a[0], labels))
        elif op in R_OPS:
            f3, f7 = R_OPS[op]
            emit(f7 << 25 | reg(a[2]) << 20 | reg(a[1]) << 15 | f3 << 12 | reg(a[0]) << 7 | 0x33)
        elif op in I_OPS:
            i_type(0x13, reg(a[0]), I_OPS[op], reg(a[1]), value(a[2], labels))
        elif op in SH_OPS:
            f3, f7 = SH_OPS[op]
            i_type(0x13, reg(a[0]), f3, reg(a[1]), f7 << 5 | value(a[2], labels) & 31)
        elif op in B_OPS:
            off = value(a[2], labels) - pc
            emit((off >> 12 & 1) << 31 | (off >> 5 & 0x3F) << 25 | reg(a[1]) << 20 | reg(a[0]) << 15
                 | B_OPS[op] << 12 | (off >> 1 & 0xF) << 8 | (off >> 11 & 1) << 7 | 0x63)
        elif op == "lw":
            imm, rs1 = mem_operand(a[1])
            i_type(0x03, reg(a[0]), 2, rs1, imm)
        elif op == "sw":
            imm, rs1 = mem_operand(a[1])
            s_type(reg(a[0]), rs1, imm)
        elif op == "lr.w":
            emit(0x02 << 27 | mem_operand(a[1])[1] << 15 | 2 << 12 | reg(a[0]) << 7 | 0x2F)
        elif op == "sc.w":
            emit(0x03 << 27 | reg(a[1]) << 20 | mem_operand(a[2])[1] << 15 | 2 << 12 | reg(a[0]) << 7 | 0x2F)
        elif op in ("lui", "auipc"):
            emit((value(a[1], labels) & 0xFFFFF) << 12 | reg(a[0]) << 7 | (0x37 if op == "lui" else 0x17))
        elif op == "li":
            v = value(a[1], labels)
            if is_small(a[1]):
                i_type(0x13, reg(a[0]), 0, 0, v)
            else:
                emit((((v + 0x800) >> 12) & 0xFFFFF) << 12 | reg(a[0]) << 7 | 0x37)
                i_type(0x13, reg(a[0]), 0, reg(a[0]), ((v + 0x800) & 0xFFF) - 0x800)
        elif op == "jal":
            jal(reg(a[0]) if len(a) == 2 else 1, a[-1])
        elif op == "j":
            jal(0, a[0])
        elif op == "jalr":
            if len(a) == 1:
                i_type(0x67, 1, 0, reg(a[0]), 0)
            elif "(" in a[1]:
                imm, rs1 = mem_operand(a[1])
                i_type(0x67, reg(a[0]), 0, rs1, imm)
            else:
                i_type(0x67, reg(a[0]), 0, reg(a[1]), value(a[2], labels) if len(a) > 2 else 0)
        elif op == "jr":
            i_type(0x67, 0, 0, reg(a[0]), 0)
        elif op == "ret":
            i_type(0x67, 0, 0, 1, 0)
        elif op == "nop":
            i_type(0x13, 0, 0, 0, 0)
        elif op == "push":
            i_type(0x13, 2, 0, 2, -4)
            s_type(reg(a[0]), 2, 0)
        elif op == "pop":
            i_type(0x03, reg(a[0]), 2, 2, 0)
            i_type(0x13, 2, 0, 2, 4)
        elif op == "halt":
            emit(M32)
        else:
            raise ValueError(f"{path.name}: unknown instruction {op} {a}")
    return mem


def signed(v):
    return v - (1 << 32) if v & 0x80000000 else v


def reference(mem, max_steps=2_000_000):
    """Sequentially consistent two-core model: one instruction per core in turn."""
    mem = list(mem)
    pc = [0, 0x200]
    x = [[0] * 32, [0] * 32]
    link = [None, None]
    done = [False, False]
    for _ in range(max_steps):
        if all(done):
            return mem
        for c in (0, 1):
            if done[c]:
                continue
            r, i = x[c], mem[pc[c] // 4 % WORDS]
            opc, rd, f3 = i & 0x7F, i >> 7 & 31, i >> 12 & 7
            a, b = r[i >> 15 & 31], r[i >> 20 & 31]
            imm = signed(i) >> 20
            nxt, out = pc[c] + 4, None
            if opc == 0x7F:
                done[c] = True
            elif opc in (0x33, 0x13):
                y = b if opc == 0x33 else imm & M32
                alt = i >> 30 & 1 and (opc == 0x33 or f3 == 5)
                out = [lambda: a - y if alt else a + y, lambda: a << (y & 31),
                       lambda: signed(a) < signed(y), lambda: a < y, lambda: a ^ y,
                       lambda: (signed(a) if alt else a) >> (y & 31),
                       lambda: a | y, lambda: a & y][f3]()
            elif opc == 0x03:
                out = mem[(a + imm & M32) // 4 % WORDS]
            elif opc == 0x23:
                addr = (a + (imm & ~31 | rd) & M32) // 4 % WORDS
                mem[addr] = b
                for k in (0, 1):
                    if link[k] == addr:
                        link[k] = None
            elif opc == 0x2F:
                addr = a // 4 % WORDS
                if i >> 27 == 0x02:
                    out, link[c] = mem[addr], addr
                else:
                    out = 0 if link[c] == addr else 1
                    if not out:
                        mem[addr] = b
                        for k in (0, 1):
                            if link[k] == addr:
                                link[k] = None
                    link[c] = None
            elif opc == 0x63:
                taken = [a == b, a != b, 0, 0, signed(a) < signed(b), signed(a) >= signed(b),
                         a < b, a >= b][f3]
                if taken:
                    off = ((i >> 31) << 12 | (i >> 7 & 1) << 11 | (i >> 25 & 0x3F) << 5
                           | (i >> 8 & 0xF) << 1)
                    nxt = pc[c] + off - (8192 if i >> 31 else 0)
            elif opc == 0x6F:
                off = ((i >> 31) << 20 | (i >> 12 & 0xFF) << 12 | (i >> 20 & 1) << 11
                       | (i >> 21 & 0x3FF) << 1)
                out, nxt = pc[c] + 4, pc[c] + off - (1 << 21 if i >> 31 else 0)
            elif opc == 0x67:
                out, nxt = pc[c] + 4, (a + imm) & ~1
            elif opc == 0x37:
                out = i & 0xFFFFF000
            elif opc == 0x17:
                out = pc[c] + (i & 0xFFFFF000)
            if out is not None and rd:
                r[rd] = int(out) & M32
            pc[c] = nxt & M32
    raise RuntimeError("reference model did not halt")


def build(work):
    subprocess.run(
        ["verilator", "--binary", "--timing", "-Wno-fatal", "-DUSE_VIVADO", "--top-module", "sim_tb",
         f"-I{ROOT}/include", f"-I{ROOT}/source", "-y", f"{ROOT}/source", "-y", f"{ROOT}/include", "+libext+.sv+.vh", "-Mdir", str(work / "obj"),
         str(ROOT / "include/cpu_types_pkg.vh"), str(ROOT / "testbench/sim_tb.sv")],
        check=True, capture_output=True, text=True)
    return work / "obj" / "Vsim_tb"


def random_body(rng, label, offsets, atomics):
    """Instructions full of back-to-back hazards. Memory accesses use x10 + offsets."""
    r = lambda: f"x{rng.randint(5, 9)}"
    body = []
    for n in range(rng.randint(6, 30)):
        skip = f"{label}{n}"
        kind = rng.choice(["alu", "alu", "imm", "lw", "lw", "sw", "sw", "branch", "jal"]
                          + ["atomic"] * atomics)
        if kind == "alu":
            body.append(f"{rng.choice(list(R_OPS))} {r()}, {r()}, {r()}")
        elif kind == "imm":
            body.append(f"addi {r()}, {r()}, {rng.randint(-8, 8)}")
        elif kind in ("lw", "sw"):
            body.append(f"{kind} {r()}, {rng.choice(offsets)}(x10)")
        elif kind == "branch":
            body += [f"{rng.choice(list(B_OPS))} {r()}, {r()}, {skip}", f"addi {r()}, {r()}, 1", f"{skip}:"]
        elif kind == "jal":
            body += [f"jal x1, {skip}", f"sw {r()}, {rng.choice(offsets)}(x10)", f"{skip}:",
                     f"add {r()}, {r()}, x0"]
        else:
            body.append(f"addi x11, x10, {rng.choice(offsets)}")
            if rng.random() < 0.7:
                body.append(f"lr.w {r()}, (x11)")
            rd = r()
            body += [f"sc.w {rd}, {r()}, (x11)", f"add {r()}, {rd}, {r()}"]
    return body


def random_program(seed, dual=False):
    """Looping random program (warm and cold caches). With dual=True both cores run
    their own words of the same cache blocks and increment one shared counter, so
    there is constant invalidation but the final memory is still deterministic."""
    rng = random.Random(seed)
    lines = []
    for core in range(2 if dual else 1):
        offsets = [8 * k + 4 * core for k in range(20)] if dual else [4 * k for k in range(41)]
        lines += [f"org {0x200 * core:#x}", "li x10, 0x1000", f"li x12, {0x1200 + 0x40 * core:#x}",
                  "li x13, 4", "li x14, 0x1100"]
        lines += [f"li x{i}, {rng.randint(-3, 3)}" for i in range(5, 10)]
        lines += [f"loop{core}:"] + random_body(rng, f"s{core}_", offsets, atomics=not dual)
        if dual:
            lines += [f"add{core}:", "lr.w x15, (x14)", "addi x15, x15, 1", "sc.w x16, x15, (x14)",
                      f"bne x16, x0, add{core}"]
        lines += ["addi x13, x13, -1", f"bne x13, x0, loop{core}"]
        lines += [f"sw x{i}, {4 * i}(x12)" for i in range(5, 10)] + ["halt"]
    lines += ["org 0x1000"] + [f"cfw {rng.randint(0, 9)}" for _ in range(41)]
    return "\n".join(lines) + "\n"


def run(sim, path, work):
    image = assemble(path)
    # both cores must have a program
    if image[0x200 // 4] == 0:
        image[0x200 // 4] = M32
    (work / "meminit.mem").write_text("".join(f"{w:08x}\n" for w in image))
    out = subprocess.run([str(sim)], cwd=work, capture_output=True, text=True, timeout=300).stdout
    status, cycles = re.search(r"RESULT\s+(\w+)\s+(\d+)", out).groups()
    if status != "HALT":
        return f"FAIL  did not halt after {cycles} cycles"
    got = [int(t, 16) for t in (work / "memdump.mem").read_text().split()
           if not t.startswith(("//", "@"))]
    want = reference(image)
    bad = [k for k in range(WORDS) if got[k] != want[k]]
    if bad:
        k = bad[0]
        return (f"FAIL  {len(bad)} wrong words, first {k * 4:#06x}: "
                f"got {got[k]:08x} want {want[k]:08x}  ({cycles} cycles)")
    return f"ok    {cycles:>7} cycles"


def main():
    names = sys.argv[1:]
    fuzz = 0
    if "--fuzz" in names:  # --fuzz N: run N random programs (odd ones use both cores)
        k = names.index("--fuzz")
        fuzz = int(names[k + 1])
        del names[k:k + 2]
    paths = [p for p in sorted((ROOT / "asmFiles").glob("*.asm"))
             if (p.stem in names if names else p.stem not in SKIP and not fuzz)]
    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        try:
            sim = build(work)
        except subprocess.CalledProcessError as e:
            sys.exit(e.stderr)
        for seed in range(fuzz):
            path = work / f"fuzz{seed}.asm"
            path.write_text(random_program(seed, dual=seed % 2 == 1))
            paths.append(path)
        for path in paths:
            try:
                result = run(sim, path, work)
            except Exception as e:  # report and keep going
                result = f"ERROR {type(e).__name__}: {e}"
            failures += not result.startswith("ok")
            print(f"{path.stem:<22}{result}", flush=True)
    print(f"{len(paths) - failures}/{len(paths)} passed")
    sys.exit(bool(failures))


if __name__ == "__main__":
    main()
