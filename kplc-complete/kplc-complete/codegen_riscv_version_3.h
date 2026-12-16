#ifndef CODEGEN_RISCV_VERSION_3_H
#define CODEGEN_RISCV_VERSION_3_H

#include <stdio.h>
#include "symtab.h"

#define RESERVED_WORDS 4

typedef int RiscvLabel;

void beginRiscv(FILE* out);
int finishRiscv(void);

RiscvLabel genNewLabel(void);
void genPlaceLabel(RiscvLabel label);
void genRoutineEntry(RiscvLabel label);
void genJ(RiscvLabel label);
void genFJ(RiscvLabel label);

void genVariableAddress(Object* var);
void genVariableValue(Object* var);
void genParameterAddress(Object* param);
void genParameterValue(Object* param);
void genReturnValueAddress(Object* function);
void genPredefinedProcedureCall(Object* procedure);
void genProcedureCall(Object* procedure);
void genPredefinedFunctionCall(Object* function);
void genFunctionCall(Object* function);
int isPredefinedProcedure(Object* procedure);
int isPredefinedFunction(Object* function);

void genLC(int constant);
void genLI(void);
void genST(void);
void genINT(int words);
void genDCT(int words);
void genHL(void);
void genEP(void);
void genEF(void);
void genAD(void);
void genSB(void);
void genML(void);
void genDV(void);
void genNEG(void);
void genCV(void);
void genEQ(void);
void genNE(void);
void genGT(void);
void genGE(void);
void genLT(void);
void genLE(void);

#endif
