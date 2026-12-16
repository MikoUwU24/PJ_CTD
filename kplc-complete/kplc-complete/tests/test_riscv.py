"""Compare generated RV32IM programs with the original KPL stack machine."""

import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile


TESTS = Path(__file__).resolve().parent
PROJECT = TESTS.parent
VM_PROMPT = b"\nPress any key to exit..."

ARITHMETIC = """\
PROGRAM ARITHMETIC;
VAR X : INTEGER; I : INTEGER;
BEGIN
  X := (-(3 + 4)) * 2 / 3;
  CALL WRITEI(X);
  CALL WRITELN;
  IF X = -4 THEN CALL WRITEC('a') ELSE CALL WRITEC('x');
  IF X != -3 THEN CALL WRITEC('b') ELSE CALL WRITEC('x');
  IF X < -3 THEN CALL WRITEC('c') ELSE CALL WRITEC('x');
  IF X <= -4 THEN CALL WRITEC('d') ELSE CALL WRITEC('x');
  IF X > -5 THEN CALL WRITEC('e') ELSE CALL WRITEC('x');
  IF X >= -4 THEN CALL WRITEC('f') ELSE CALL WRITEC('x');
  IF X > 0 THEN CALL WRITEC('x') ELSE CALL WRITEC('g');
  CALL WRITELN;
  FOR I := 2 TO 1 DO CALL WRITEC('x');
  X := +4;
  FOR I := 1 TO X DO
  BEGIN
    CALL WRITEI(I);
    X := X - 1
  END
END.
"""

ARRAY_REFERENCE = """\
PROGRAM ARRAYREF;
VAR A : ARRAY(.700.) OF INTEGER; LAST : INTEGER;
PROCEDURE OUTER(VAR ITEM : INTEGER);
  PROCEDURE INCREMENT(VAR VALUE : INTEGER);
  BEGIN
    VALUE := VALUE + 1
  END;
  PROCEDURE FORWARD;
  BEGIN
    CALL INCREMENT(ITEM)
  END;
BEGIN
  CALL FORWARD
END;
BEGIN
  A(.699.) := 41;
  LAST := 7;
  CALL OUTER(A(.699.));
  CALL WRITEI(A(.699.));
  CALL WRITEC(' ');
  CALL WRITEI(LAST)
END.
"""

MIXED_INPUT = """\
PROGRAM MIXEDINPUT;
BEGIN
  CALL WRITEI(READI);
  CALL WRITEC(READC);
  CALL WRITEI(READI);
  CALL WRITEC(READC)
END.
"""

DIVIDE_BY_ZERO = """\
PROGRAM DIVIDEZERO;
BEGIN
  CALL WRITEI(7);
  CALL WRITEI(4 / 0)
END.
"""

STACK_OVERFLOW = """\
PROGRAM OVERFLOW;
PROCEDURE RECURSE;
BEGIN
  CALL RECURSE
END;
BEGIN
  CALL RECURSE
END.
"""

LONG_BRANCH = (
    "PROGRAM LONGBRANCH;\n"
    "VAR X : INTEGER;\n"
    "BEGIN\n"
    "  X := 0;\n"
    "  WHILE X < 1 DO\n"
    "  BEGIN\n"
    + "    X := X + 1;\n" * 230
    + "  END;\n"
    "  CALL WRITEI(X)\n"
    "END.\n"
)


def run(command, input_data=b"", expected_status=0):
    result = subprocess.run(command, input=input_data, capture_output=True, timeout=30)
    if result.returncode != expected_status:
        raise RuntimeError(
            f"{subprocess.list2cmdline([str(arg) for arg in command])}\n"
            f"Expected status {expected_status}, got {result.returncode}.\n"
            f"stdout: {result.stdout!r}\nstderr: {result.stderr!r}"
        )
    return result.stdout


def normalise_newlines(output):
    # The VM uses C text-mode stdout, which emits CRLF on Windows.
    return output.replace(b"\r\n", b"\n") if os.name == "nt" else output


def build_vm(scratch):
    interpreter = PROJECT / "interpreter"
    main = interpreter / "main.c"
    vm = interpreter / "VM_duongnn.c"
    executable = scratch / ("kplrun.exe" if os.name == "nt" else "kplrun")

    if os.name == "nt":
        # Avoid Windows text-mode bytecode reading and input flushing in the
        # temporary copy of the VM used to compare stdin with POSIX behavior.
        main_code = main.read_text(encoding="utf-8")
        vm_code = vm.read_text(encoding="utf-8")
        main = scratch / "vm_main.c"
        vm = scratch / "vm_runtime.c"
        main.write_text(
            main_code.replace('fopen(argv[1],"r")', 'fopen(argv[1],"rb")'),
            encoding="utf-8",
        )
        vm.write_text(vm_code.replace("fflush(stdin);", ""), encoding="utf-8")
    run(
        [
            os.environ.get("CC", "gcc"),
            "-I",
            interpreter,
            main,
            vm,
            interpreter / "instructions.c",
            "-o",
            executable,
        ]
    )
    return executable


def compile_program(compiler, source, target, *options):
    output = run([compiler, source, target, *options])
    if not target.is_file():
        raise RuntimeError(f"{source.name}: compiler did not create {target.name}.\n{output!r}")
    return normalise_newlines(output)


def compare(name, actual, expected):
    if actual != expected:
        raise RuntimeError(f"{name}\nExpected {expected!r}\nGot {actual!r}")


def check_program(
    compiler, vm, rars, scratch, source, input_data, *,
    golden=None, expected_output=None, expected_status=0, check_dump=False,
):
    legacy = scratch / source.with_suffix(".bin").name
    assembly = scratch / source.with_suffix(".s").name
    compile_program(compiler, source, legacy, "-vm")
    if golden is not None and legacy.read_bytes() != golden.read_bytes():
        raise RuntimeError(f"{source.name}: -vm bytecode differs from {golden.name}.")

    dump_options = ("-dump",) if check_dump else ()
    dump = compile_program(compiler, source, assembly, *dump_options)
    if check_dump:
        compare(f"{source.name}: assembly dump", dump, normalise_newlines(assembly.read_bytes()))

    vm_output = normalise_newlines(run([vm, legacy, "-c=10000"], input_data))
    before, prompt, after = vm_output.rpartition(VM_PROMPT)
    if not prompt:
        raise RuntimeError(f"{source.name}: VM did not finish normally.\n{vm_output!r}")
    vm_output = before + after

    rars_output = normalise_newlines(
        run(
            ["java", "-jar", rars, "nc", "me", "ae2", "se2", assembly],
            input_data,
            expected_status,
        )
    )
    if expected_output is not None:
        compare(f"{source.name}: original VM output", vm_output, expected_output)
    compare(f"{source.name}: RARS output", rars_output, vm_output)
    print(f"{source.stem}: OK")


def run_tests(compiler, rars, scratch):
    vm = build_vm(scratch)
    inputs = {
        3: b"abcd",
        4: b"3 10 20 30\nn\n",
        8: (PROJECT / "input8.txt").read_bytes(),
        9: b"5 3\n",
    }
    for number in range(1, 10):
        name = f"example{number}"
        check_program(
            compiler,
            vm,
            rars,
            scratch,
            TESTS / f"{name}.kpl",
            inputs.get(number, b""),
            golden=TESTS / "expected" / name,
            check_dump=number == 2,
        )

    cases = [
        ("arithmetic", ARITHMETIC, b"", b"-4\nabcdefg\n12", 0),
        ("array_reference", ARRAY_REFERENCE, b"", b"42 7", 0),
        ("mixed_input", MIXED_INPUT, b"\t-12x" + b" " * 260 + b"+034\n", b"-12x34\n", 0),
        ("long_branch", LONG_BRANCH, b"", b"230", 0),
        ("divide_by_zero", DIVIDE_BY_ZERO, b"", b"7Runtime error: Divide by zero!\n", 1),
        ("stack_overflow", STACK_OVERFLOW, b"", b"Runtime error: Stack overflow!\n", 1),
    ]
    for name, program, input_data, output, status in cases:
        source = scratch / f"{name}.kpl"
        source.write_bytes(program.encode("ascii"))
        check_program(
            compiler, vm, rars, scratch, source, input_data,
            expected_output=output, expected_status=status,
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("compiler", type=Path, help="path to kplc_riscv")
    parser.add_argument("rars", type=Path, help="path to the RARS jar")
    args = parser.parse_args()
    compiler = args.compiler.resolve()
    rars = args.rars.resolve()
    if os.name == "nt" and not compiler.is_file():
        compiler = Path(f"{compiler}.exe")
    for path in (compiler, rars):
        if not path.is_file():
            parser.error(f"File not found: {path}")

    try:
        with tempfile.TemporaryDirectory(prefix="kpl-riscv-") as directory:
            run_tests(compiler, rars, Path(directory))
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
