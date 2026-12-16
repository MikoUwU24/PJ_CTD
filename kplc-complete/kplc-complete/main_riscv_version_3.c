#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "codegen_riscv_version_3.h"
#include "parser.h"
#include "reader.h"

FILE* openTemporaryAssembly(void);

static int copyAssembly(FILE* source, FILE* destination) {
  char buffer[4096];
  size_t bytes;

  if (fseek(source, 0, SEEK_SET) != 0) return IO_ERROR;
  while ((bytes = fread(buffer, 1, sizeof(buffer), source)) != 0) {
    if (fwrite(buffer, 1, bytes, destination) != bytes) return IO_ERROR;
  }
  return ferror(source) || fflush(destination) != 0 ? IO_ERROR : IO_SUCCESS;
}

static int saveAssembly(FILE* source, const char* path) {
  FILE* output = fopen(path, "wb");
  int status;

  if (!output) return IO_ERROR;
  status = copyAssembly(source, output);
  if (fclose(output) != 0) return IO_ERROR;
  return status;
}

int main(int argc, char* argv[]) {
  FILE* assembly;
  int status;

  if (argc < 3 || argc > 4 || (argc == 4 && strcmp(argv[3], "-dump") != 0)) {
    fprintf(stderr, "Usage: kplc_riscv_version_3 input.kpl output.s [-dump]\n");
    return EXIT_FAILURE;
  }

  /* Stage final assembly text so a parser error leaves the output alone. */
  assembly = openTemporaryAssembly();
  if (!assembly) {
    fprintf(stderr, "kplc_riscv_version_3: can't open temporary assembly stream\n");
    return EXIT_FAILURE;
  }

  beginRiscv(assembly);
  if (compile(argv[1]) == IO_ERROR) {
    fprintf(stderr, "kplc_riscv_version_3: can't read '%s'\n", argv[1]);
    fclose(assembly);
    return EXIT_FAILURE;
  }

  status = finishRiscv();
  if (status == IO_SUCCESS) status = saveAssembly(assembly, argv[2]);
  if (status == IO_ERROR) {
    fprintf(stderr, "kplc_riscv_version_3: can't write '%s'\n", argv[2]);
  } else if (argc == 4 && copyAssembly(assembly, stdout) == IO_ERROR) {
    fprintf(stderr, "kplc_riscv_version_3: can't write code dump\n");
    status = IO_ERROR;
  }
  fclose(assembly);
  return status == IO_SUCCESS ? EXIT_SUCCESS : EXIT_FAILURE;
}
