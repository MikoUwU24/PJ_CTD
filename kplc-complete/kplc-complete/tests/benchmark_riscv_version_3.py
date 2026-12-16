"""Measure assembled .text bytes, executed instructions and static operand traffic."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from test_riscv_version_3 import DEMOS, common


def measure(compiler, jar, source, data, directory):
    directory.mkdir()
    asm = directory / "program.s"
    dump = directory / "text.bin"
    common.compile_program(compiler, source, asm)
    run = subprocess.run(
        ["java", "-jar", jar, "nc", "me", "ae2", "se2", "ic", "dump", ".text", "Binary", dump, asm],
        input=data, capture_output=True, timeout=60, check=True,
    )
    count = re.findall(rb"^\s*(\d+)\s*$", run.stderr, flags=re.M)
    if len(count) != 1:
        raise ValueError(f"Missing RARS instruction count: {run.stderr!r}")
    text = asm.read_text()
    # In V2 (3-reg ring: 8(sp)) and V3 (24-reg ring: 92(sp)), a capacity spill
    # stores the deepest cached register immediately before the next push.
    stores = len(re.findall(r"sw \w+, (?:8|92)\(sp\)\n    addi sp, sp, -4", text))
    loads = len(re.findall(r"^    lw \w+, 0\(sp\)", text, re.M))
    sp = len(re.findall(r"^    (?:mv|add|addi|andi) sp,", text, re.M))
    return (dump.stat().st_size, int(count[0]), stores, loads, sp), run.stdout


def benchmark(compilers, jar, scratch):
    cases = []
    for n in (2, 7, 8, 9):
        data = {8: (common.PROJECT / "input8.txt").read_bytes(), 9: b"5 3\n"}.get(n, b"")
        cases.append((common.TESTS / f"example{n}.kpl", data))
    for name, program in DEMOS.items():
        path = scratch / f"{name}.kpl"
        path.write_text(program, encoding="ascii")
        cases.append((path, b""))
    print("program,compiler,text_bytes,ic,spill_stores,operand_loads,sp_writes", flush=True)
    with ThreadPoolExecutor(max_workers=3) as pool:
        for path, data in cases:
            jobs = [pool.submit(measure, c, jar, path, data, scratch / f"{path.stem}-{i}")
                    for i, c in enumerate(compilers)]
            results = [job.result() for job in jobs]
            for compiler, (counts, output) in zip(compilers, results):
                common.compare(path.stem, output, results[0][1])
                print(path.stem, compiler.stem, *counts, sep=",", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rars", type=Path)
    parser.add_argument("compilers", nargs="+", type=Path)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="kpl-v3-benchmark-") as directory:
        benchmark([c.resolve() for c in args.compilers], args.rars.resolve(), Path(directory))

