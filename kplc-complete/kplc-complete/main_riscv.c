#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "codegen.h"
#include "codegen_riscv.h"
#include "parser.h"
#include "reader.h"

static void printUsage(void) {
  fprintf(stderr, "Usage: kplc_riscv input.kpl output [-vm] [-dump]\n");
  fprintf(stderr, "  Default output: RV32IM assembly for RARS\n");
  fprintf(stderr, "  -vm: write original KPL stack-machine bytecode\n");
  fprintf(stderr, "  -dump: also print the selected output as text\n");
}

static int saveAssembly(const char* fileName) {
  FILE* output = fopen(fileName, "wb");
  int status;

  if (output == NULL) return IO_ERROR;
  status = writeRiscvCode(output);
  if (fclose(output) != 0) return IO_ERROR;
  return status;
}

int main(int argc, char* argv[]) {
  int useVM = 0;
  int dump = 0;
  int status;
  int i;

  if (argc < 3) {
    printUsage();
    return EXIT_FAILURE;
  }
  for (i = 3; i < argc; i++) {
    if (strcmp(argv[i], "-vm") == 0) {
      useVM = 1;
    } else if (strcmp(argv[i], "-dump") == 0) {
      dump = 1;
    } else {
      fprintf(stderr, "kplc_riscv: unknown option '%s'\n", argv[i]);
      printUsage();
      return EXIT_FAILURE;
    }
  }

  initCodeBuffer();
  if (compile(argv[1]) == IO_ERROR) {
    fprintf(stderr, "kplc_riscv: can't read '%s'\n", argv[1]);
    cleanCodeBuffer();
    return EXIT_FAILURE;
  }

  status = useVM ? serialize(argv[2]) : saveAssembly(argv[2]);
  if (status == IO_ERROR) {
    fprintf(stderr, "kplc_riscv: can't write '%s'\n", argv[2]);
  } else if (dump) {
    if (useVM) {
      printCodeBuffer();
    } else {
      status = writeRiscvCode(stdout);
    }
    if (fflush(stdout) != 0) status = IO_ERROR;
    if (status == IO_ERROR) fprintf(stderr, "kplc_riscv: can't write code dump\n");
  }

  cleanCodeBuffer();
  return status == IO_SUCCESS ? EXIT_SUCCESS : EXIT_FAILURE;
}
