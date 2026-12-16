#ifndef CODEGEN_RISCV_H
#define CODEGEN_RISCV_H

#include <stdio.h>

/* Write the current code buffer as RARS RV32IM assembly. */
int writeRiscvCode(FILE* out);

#endif
