"""Verify V3 (direct stack emitter with 24-register ring cache) on RARS."""
import argparse
from pathlib import Path
import re
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
import test_riscv as common
import test_riscv_version_2 as baseline


def nested(numbers, tail, operator="+"):
    for value in reversed(numbers):
        tail = f"{value} {operator} ({tail})"
    return tail


def program(body, declarations=""):
    return f"PROGRAM DEMO;\n{declarations}\nBEGIN\n{body}\nEND.\n"


DEMOS = {
    "short_sum": program("CALL WRITEI(2 + 3)"),
    "deep_sum": program(
        "A := 1; B := 2; C := 3; D := 4; CALL WRITEI(A + (B + (C + D)))",
        "VAR A: INTEGER; B: INTEGER; C: INTEGER; D: INTEGER;",
    ),
    "across_call": program(
        "X := 10; Y := 4; CALL WRITEI(X + F(Y))",
        "VAR X: INTEGER; Y: INTEGER;\nFUNCTION F(V: INTEGER): INTEGER; BEGIN F := V + 1 END;",
    ),
}


def check(compiler, rars, scratch, name, source, expected, data=b"", status=0):
    path = scratch / f"{name}.kpl"
    assembly = scratch / f"{name}_riscv_version_3.s"
    path.write_text(source, encoding="ascii")
    common.compile_program(compiler, path, assembly)
    result = common.run(["java", "-jar", rars, "nc", "me", "ae2", "se2", assembly],
                        data, expected_status=status)
    common.compare(name, common.normalise_newlines(result), expected)
    print(f"{name}: OK")
    return assembly.read_text()


def run_tests(compiler, rars, scratch):
    baseline.run_tests(compiler, rars, scratch)
    for size in (4, 15, 24, 29):
        # Subtraction exposes swapped operands, including the oldest spill.
        value = size
        for x in reversed(range(1, size)):
            value = x - value
        expr = nested(range(1, size), str(size), "-")
        asm = check(compiler, rars, scratch, f"pressure_{size}",
                    program(f"CALL WRITEI({expr})"), str(value).encode())
        body = asm.split("    li a7, 1\n")[0]
        registers = re.findall(r"^    li (\w+), \d+$", body, re.M)
        # Exclude the initial stack-size setup "li t0, 8192"
        registers = registers[1:]
        assert len(set(registers)) == min(size, 24), f"size={size}, regs={set(registers)}"
        spills = re.findall(r"^    sw \w+, 92\(sp\)$", body, re.M)
        reloads = re.findall(r"^    lw \w+, 0\(sp\)$", body, re.M)
        assert (len(spills) > 0) == (size > 24), f"size={size}, spills={len(spills)}"
        assert (len(reloads) > 0) == (size > 24), f"size={size}, reloads={len(reloads)}"

    heavy = nested(range(1, 25), "F(Y - 1)")
    recursion = f"""FUNCTION F(Y: INTEGER): INTEGER;
BEGIN IF Y = 0 THEN F := READI ELSE F := {heavy} END;"""
    check(compiler, rars, scratch, "recursive_full_regs",
          program("CALL WRITEI(F(3))", recursion), b"907", b"7\n")

    read = nested(range(1, 25), "CODE(READC) + READI")
    check(compiler, rars, scratch, "busy_io",
          program(f"CALL WRITEI({read})", """FUNCTION CODE(C: CHAR): INTEGER;
BEGIN IF C = 'X' THEN CODE := 1 ELSE CODE := 0 END;"""), b"306", b"X5\n")

    combine = """FUNCTION F(A: INTEGER; B: INTEGER): INTEGER;
BEGIN F := A / B END;"""
    check(compiler, rars, scratch, "nested_arguments",
          program("CALL WRITEI(3 + F(F(36, 3), F(6, 2)))", combine), b"7")

    overflow = b"Runtime error: Stack overflow!\n"
    for size in (2042, 2043):
        check(compiler, rars, scratch, f"main_limit_{size}",
              program("CALL WRITEI(2 + 3)", f"VAR A: ARRAY(.{size}.) OF INTEGER;"),
              b"5" if size == 2042 else overflow, status=int(size > 2042))
    for size in (2038, 2039):
        proc = f"""PROCEDURE P;
VAR A: ARRAY(.{size}.) OF INTEGER;
BEGIN CALL WRITEI(7); CALL WRITEI(2 + 3) END;"""
        check(compiler, rars, scratch, f"callee_limit_{size}", program("CALL P", proc),
              b"75" if size == 2038 else b"7" + overflow, status=int(size > 2038))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path)
    parser.add_argument("rars", type=Path)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="kpl-riscv-v3-") as directory:
        run_tests(args.compiler.resolve(), args.rars.resolve(), Path(directory))
