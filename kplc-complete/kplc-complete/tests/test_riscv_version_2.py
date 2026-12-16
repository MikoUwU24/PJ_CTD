"""Check the direct emitter against the original KPL fixtures and RARS."""

import argparse
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
import test_riscv as v1_tests


REGISTER_EXPRESSIONS = """\
PROGRAM REGISTERTEST;
VAR X : INTEGER;
FUNCTION F(Y : INTEGER) : INTEGER;
BEGIN
  IF Y = 0 THEN F := 1 ELSE F := Y + F(Y - 1)
END;
BEGIN
  X := 1 + (2 + (3 + (4 + 5)));
  CALL WRITEI(X);
  CALL WRITEC(' ');
  X := 7 + (8 + (9 + (10 + F(2)))) + READI;
  CALL WRITEI(X)
END.
"""


def check_program(compiler, rars, scratch, source, data, expected, status=0, dump=False):
    assembly = scratch / f"{source.stem}_riscv_version_2.s"
    options = ("-dump",) if dump else ()
    printed = v1_tests.compile_program(compiler, source, assembly, *options)
    if dump:
        v1_tests.compare("assembly dump", printed, assembly.read_bytes())
    output = v1_tests.run(
        ["java", "-jar", rars, "nc", "me", "ae2", "se2", assembly],
        data,
        expected_status=status,
    )
    v1_tests.compare(source.name, v1_tests.normalise_newlines(output), expected)
    print(f"{source.stem}: OK")


def run_tests(compiler, rars, scratch):
    vm = v1_tests.build_vm(scratch)
    inputs = {
        3: b"abcd",
        4: b"3 10 20 30\nn\n",
        8: (v1_tests.PROJECT / "input8.txt").read_bytes(),
        9: b"5 3\n",
    }
    for number in range(1, 10):
        name = f"example{number}"
        data = inputs.get(number, b"")
        original = v1_tests.run([vm, v1_tests.TESTS / "expected" / name], data)
        expected = v1_tests.normalise_newlines(original)
        if not expected.endswith(v1_tests.VM_PROMPT):
            raise RuntimeError(f"{name}: VM did not finish normally: {expected!r}")
        check_program(
            compiler, rars, scratch, v1_tests.TESTS / f"{name}.kpl", data,
            expected.removesuffix(v1_tests.VM_PROMPT), dump=number == 2,
        )

    # Inputs and expected results verified by the V1 VM comparison suite.
    cases = [
        ("arithmetic", v1_tests.ARITHMETIC, b"", b"-4\nabcdefg\n12", 0),
        ("array_reference", v1_tests.ARRAY_REFERENCE, b"", b"42 7", 0),
        ("mixed_input", v1_tests.MIXED_INPUT, b"\t-12x" + b" " * 260 + b"+034\n", b"-12x34\n", 0),
        ("long_branch", v1_tests.LONG_BRANCH, b"", b"230", 0),
        ("divide_by_zero", v1_tests.DIVIDE_BY_ZERO, b"", b"7Runtime error: Divide by zero!\n", 1),
        ("stack_overflow", v1_tests.STACK_OVERFLOW, b"", b"Runtime error: Stack overflow!\n", 1),
        ("register_expressions", REGISTER_EXPRESSIONS, b"5\n", b"15 43", 0),
    ]
    for name, program, data, expected, status in cases:
        source = scratch / f"{name}.kpl"
        source.write_text(program, encoding="ascii")
        check_program(compiler, rars, scratch, source, data, expected, status)

    invalid = scratch / "invalid.kpl"
    invalid.write_text("PROGRAM INVALID; BEGIN END", encoding="ascii")
    output = scratch / "keep.s"
    output.write_bytes(b"existing output\n")
    result = subprocess.run([compiler, invalid, output], capture_output=True, timeout=30)
    if b"Missing" not in result.stdout:
        raise RuntimeError(f"Expected parser diagnostic: {result.stdout!r} {result.stderr!r}")
    v1_tests.compare("output after syntax error", output.read_bytes(), b"existing output\n")
    print("output_on_error: OK")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path)
    parser.add_argument("rars", type=Path)
    args = parser.parse_args()
    compiler, rars = args.compiler.resolve(), args.rars.resolve()
    for path in (compiler, rars):
        if not path.is_file():
            parser.error(f"File not found: {path}")

    try:
        with TemporaryDirectory(prefix="kpl-riscv-v2-") as directory:
            run_tests(compiler, rars, Path(directory))
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
