#include <string.h>

#include "codegen_riscv_version_3.h"
#include "reader.h"

#define STACK_WORDS 2048
#define WORD_BYTES 4
#define INPUT_BYTES 128
#define OPERAND_REGISTERS 24

extern SymTab* symtab;
extern Object* readiFunction;
extern Object* readcFunction;
extern Object* writeiProcedure;
extern Object* writecProcedure;
extern Object* writelnProcedure;

static FILE* assembly;
static RiscvLabel nextLabel;
static int readsInput;
static int readsInteger;
static int writesChar;

/* sp reserves space for every live operand. The cached operands are the
 * top part of that stack, ordered from deepest to top in a ring of all 24
 * allocatable RV32IM registers. ra is used as scratch
 * because every KPL routine saves ra at -12(s0) on entry and restores it
 * before returning; all cached operands are flushed before any call.
 */
static const char* const operandRegisters[OPERAND_REGISTERS] = {
  "t3", "t4", "t5", "a3", "a4", "a5", "a6", "t2", "t1", "t0", "t6",
  "a0", "a1", "a2", "a7",
  "s1", "s4", "s5", "s6", "s7", "s8", "s9", "s10", "s11"
};
static int oldestOperandRegister;
static int cachedOperands;

static void emit(const char* text) {
  fputs(text, assembly);
}

static const char* operandRegister(int index) {
  return operandRegisters[(oldestOperandRegister + index) % OPERAND_REGISTERS];
}

static const char* readTop(const char* scratch) {
  if (cachedOperands) return operandRegister(cachedOperands - 1);
  fprintf(assembly, "    lw %s, 0(sp)\n", scratch);
  return scratch;
}

static void flushOperands(void) {
  int i;

  for (i = 0; i < cachedOperands; i++) {
    fprintf(assembly, "    sw %s, %d(sp)\n", operandRegister(i),
            (cachedOperands - i - 1) * WORD_BYTES);
  }
  cachedOperands = 0;
  oldestOperandRegister = 0;
}

void beginRiscv(FILE* out) {
  assembly = out;
  nextLabel = 0;
  readsInput = 0;
  readsInteger = 0;
  writesChar = 0;
  oldestOperandRegister = 0;
  cachedOperands = 0;

  fprintf(assembly,
          "# KPL V3: sp grows down, s0 is the current frame boundary.\n"
          "# s2 is the initial boundary, s3 is the stack limit.\n"
          "# 24 operand registers (t3-s11) cache the top operand slots within a block.\n"
          ".text\n.globl main\nmain:\n"
          "    andi sp, sp, -16\n    mv s2, sp\n    mv s0, sp\n"
          "    li t0, %d\n    sub s3, sp, t0\n", STACK_WORDS * WORD_BYTES);
}

RiscvLabel genNewLabel(void) {
  return nextLabel++;
}

static void emitLabel(RiscvLabel label) {
  fprintf(assembly, "kpl_L_%d:\n", label);
}

void genPlaceLabel(RiscvLabel label) {
  /* Match the stack layout of jumps entering this label. */
  flushOperands();
  emitLabel(label);
}

void genJ(RiscvLabel label) {
  flushOperands();
  fprintf(assembly, "    j kpl_L_%d\n", label);
}

void genFJ(RiscvLabel label) {
  RiscvLabel keepGoing = genNewLabel();
  const char* condition = readTop("ra");

  /* Leave the condition in its stack slot before releasing it, too. */
  flushOperands();
  fprintf(assembly, "    addi sp, sp, 4\n    bnez %s, kpl_L_%d\n    j kpl_L_%d\n",
          condition, keepGoing, label);
  emitLabel(keepGoing);
}

static void checkStack(void) {
  RiscvLabel ok = genNewLabel();

  fprintf(assembly, "    bgeu sp, s3, kpl_L_%d\n", ok);
  emit("    j kpl_stack_overflow\n");
  emitLabel(ok);
}

static const char* pushOperand(void) {
  if (cachedOperands == OPERAND_REGISTERS) {
    /* Make room by materializing the deepest cached operand. */
    fprintf(assembly, "    sw %s, %d(sp)\n", operandRegister(0),
            (OPERAND_REGISTERS - 1) * WORD_BYTES);
    oldestOperandRegister = (oldestOperandRegister + 1) % OPERAND_REGISTERS;
    cachedOperands--;
  }
  emit("    addi sp, sp, -4\n");
  checkStack();
  return operandRegister(cachedOperands++);
}

static const char* peekOperand(void) {
  const char* value = readTop(operandRegister(0));
  if (cachedOperands == 0) cachedOperands = 1;
  return value;
}

static const char* popOperand(const char* scratch) {
  const char* value = readTop(scratch);

  if (cachedOperands) {
    cachedOperands--;
    if (cachedOperands == 0) {
      /* A following peek must keep this popped value available. */
      oldestOperandRegister = (oldestOperandRegister + 1) % OPERAND_REGISTERS;
    }
  }
  emit("    addi sp, sp, 4\n");
  return value;
}

static void resizeStack(int words, int reserve) {
  int bytes;

  flushOperands();
  if (words < 0 || words > STACK_WORDS) {
    emit("    j kpl_stack_overflow\n");
    return;
  }
  bytes = (reserve ? -words : words) * WORD_BYTES;
  if (bytes >= -2048 && bytes <= 2047) {
    fprintf(assembly, "    addi sp, sp, %d\n", bytes);
  } else {
    fprintf(assembly, "    li t0, %d\n    add sp, sp, t0\n", bytes);
  }
  if (reserve) checkStack();
}

void genINT(int words) { resizeStack(words, 1); }
void genDCT(int words) { resizeStack(words, 0); }

/* Each frame boundary is one word above its result slot.
 * At -8, -12 and -16 are the caller frame, saved ra and static link.
 */
static const char* emitScopeFrame(const Scope* target, const char* counter) {
  const Scope* current = symtab->currentScope;
  int level = 0;

  while (current != target) {
    current = current->outer;
    level++;
  }

  if (level == 0) {
    return "s0";
  } else if (level == 1) {
    emit("    lw ra, -16(s0)\n");
  } else {
    RiscvLabel step = genNewLabel();
    fprintf(assembly, "    mv ra, s0\n    li %s, %d\n", counter, level);
    emitLabel(step);
    fprintf(assembly, "    lw ra, -16(ra)\n    addi %s, %s, -1\n"
                      "    bnez %s, kpl_L_%d\n", counter, counter, counter, step);
  }
  return "ra";
}

/* Address values live on the stack as word indices, so array strides
 * from the parser can be added directly. Index i lives at s2 - 4*i - 4.
 */
static void genFrameAddress(const Scope* scope, int offset) {
  const char* value = pushOperand();
  const char* base = emitScopeFrame(scope, value);
  fprintf(assembly, "    sub %s, s2, %s\n    srli %s, %s, 2\n",
          value, base, value, value);
  if (offset >= -2048 && offset <= 2047) {
    fprintf(assembly, "    addi %s, %s, %d\n", value, value, offset);
  } else {
    fprintf(assembly, "    li ra, %d\n    add %s, %s, ra\n", offset, value, value);
  }
}

static void genFrameValue(const Scope* scope, int offset) {
  const char* value = pushOperand();
  const char* base = emitScopeFrame(scope, value);
  if (offset >= 0 && offset < 512) {
    fprintf(assembly, "    lw %s, %d(%s)\n", value, -(offset + 1) * WORD_BYTES, base);
  } else {
    fprintf(assembly, "    li %s, %d\n    slli %s, %s, 2\n"
                      "    sub ra, %s, %s\n    lw %s, -4(ra)\n",
            value, offset, value, value, base, value, value);
  }
}

void genVariableAddress(Object* var) {
  genFrameAddress(var->varAttrs->scope, var->varAttrs->localOffset);
}

void genVariableValue(Object* var) {
  genFrameValue(var->varAttrs->scope, var->varAttrs->localOffset);
}

void genParameterAddress(Object* param) {
  genFrameAddress(param->paramAttrs->scope, param->paramAttrs->localOffset);
}

void genParameterValue(Object* param) {
  genFrameValue(param->paramAttrs->scope, param->paramAttrs->localOffset);
}

void genReturnValueAddress(Object* function) {
  genFrameAddress(function->funcAttrs->scope, 0);
}

void genLC(int constant) {
  const char* value = pushOperand();
  fprintf(assembly, "    li %s, %d\n", value, constant);
}

/* Convert a word index to a byte address for a load or store. */
static void emitIndirect(const char* operation, const char* index, const char* value) {
  fprintf(assembly, "    slli ra, %s, 2\n    sub ra, s2, ra\n    %s %s, -4(ra)\n",
          index, operation, value);
}

void genLI(void) {
  const char* address = peekOperand();
  emitIndirect("lw", address, address);
}

void genST(void) {
  const char* value = popOperand("t1");
  const char* address = popOperand("ra");
  emitIndirect("sw", address, value);
}

void genCV(void) {
  const char* value = peekOperand();
  const char* copy = pushOperand();
  fprintf(assembly, "    mv %s, %s\n", copy, value);
}

void genNEG(void) {
  const char* value = peekOperand();
  fprintf(assembly, "    neg %s, %s\n", value, value);
}

static const char* genBinary(const char* operation, int reverse) {
  const char* right = popOperand("ra");
  const char* left = peekOperand();

  fprintf(assembly, "    %s %s, %s, %s\n", operation, left,
          reverse ? right : left, reverse ? left : right);
  return left;
}

void genAD(void) { genBinary("add", 0); }
void genSB(void) { genBinary("sub", 0); }
void genML(void) { genBinary("mul", 0); }
void genLT(void) { genBinary("slt", 0); }
void genGT(void) { genBinary("slt", 1); }

static void genEquality(const char* test) {
  const char* value = genBinary("xor", 0);
  fprintf(assembly, "    %s %s, %s\n", test, value, value);
}

void genEQ(void) { genEquality("seqz"); }
void genNE(void) { genEquality("snez"); }

static void genNotLess(int reverse) {
  const char* value = genBinary("slt", reverse);
  fprintf(assembly, "    xori %s, %s, 1\n", value, value);
}

void genGE(void) { genNotLess(0); }
void genLE(void) { genNotLess(1); }

void genDV(void) {
  RiscvLabel ok = genNewLabel();
  const char* right = popOperand("ra");
  const char* left = peekOperand();

  fprintf(assembly, "    bnez %s, kpl_L_%d\n    j kpl_divide_by_zero\n", right, ok);
  emitLabel(ok);
  fprintf(assembly, "    div %s, %s, %s\n", left, left, right);
}

void genRoutineEntry(RiscvLabel label) {
  genPlaceLabel(label);
  emit("    sw ra, -12(s0)\n");
}

static void genCall(const Scope* parent, RiscvLabel entry) {
  const char* frame;

  flushOperands();
  frame = emitScopeFrame(parent, "t1");
  fprintf(assembly, "    sw s0, -8(sp)\n    sw %s, -16(sp)\n    mv s0, sp\n"
                    "    jal kpl_L_%d\n", frame, entry);
}

void genProcedureCall(Object* procedure) {
  genCall(procedure->procAttrs->scope->outer, procedure->procAttrs->codeAddress);
}

void genFunctionCall(Object* function) {
  genCall(function->funcAttrs->scope->outer, function->funcAttrs->codeAddress);
}

static void genReturn(const char* restoreStack) {
  flushOperands();
  emit("    lw ra, -12(s0)\n");
  emit(restoreStack);
  emit("    lw s0, -8(s0)\n    ret\n");
}

void genEP(void) { genReturn("    mv sp, s0\n"); }
void genEF(void) { genReturn("    addi sp, s0, -4\n"); }

void genHL(void) {
  emit("    li a0, 0\n    li a7, 93\n    ecall\n");
}

int isPredefinedProcedure(Object* procedure) {
  return procedure == writeiProcedure || procedure == writecProcedure ||
         procedure == writelnProcedure;
}

int isPredefinedFunction(Object* function) {
  return function == readiFunction || function == readcFunction;
}

void genPredefinedProcedureCall(Object* procedure) {
  if (procedure == writeiProcedure) {
    const int inRegister = cachedOperands > 0;
    const char* value = popOperand("a0");
    if (cachedOperands > 0) flushOperands();
    if (inRegister && strcmp(value, "a0") != 0) {
      fprintf(assembly, "    mv a0, %s\n", value);
    }
    emit("    li a7, 1\n    ecall\n");
  } else if (procedure == writecProcedure) {
    const char* value = popOperand("ra");
    if (cachedOperands > 0) flushOperands();
    writesChar = 1;
    if (strcmp(value, "a1") == 0) {
      emit("    mv ra, a1\n");
      value = "ra";
    }
    fprintf(assembly, "    la a1, kpl_output_byte\n    sb %s, 0(a1)\n"
                      "    li a0, 1\n    li a2, 1\n    li a7, 64\n    ecall\n", value);
  } else {
    if (cachedOperands > 0) flushOperands();
    emit("    li a0, 10\n    li a7, 11\n    ecall\n");
  }
}

void genPredefinedFunctionCall(Object* function) {
  const char* value;

  flushOperands();
  readsInput = 1;
  if (function == readiFunction) {
    readsInteger = 1;
    emit("    jal kpl_read_integer\n");
  } else {
    RiscvLabel ok = genNewLabel();
    fprintf(assembly, "    jal t6, kpl_read_byte\n    bgez a0, kpl_L_%d\n"
                      "    j kpl_io_error\n", ok);
    emitLabel(ok);
    emit("    slli a0, a0, 24\n    srai a0, a0, 24\n");
  }
  value = pushOperand();
  if (strcmp(value, "a0") != 0) fprintf(assembly, "    mv %s, a0\n", value);
}

static void emitInput(void) {
  /* t6 holds the byte reader's return address. Using it avoids writing
   * temporary bookkeeping into KPL stack slots below sp.
   */
  fprintf(assembly,
          "\nkpl_read_byte:\n"
          "    la t0, kpl_input_state\n    lw t1, 0(t0)\n    lw t2, 4(t0)\n"
          "    bltu t1, t2, kpl_input_ready\n"
          "    li a0, 0\n    la a1, kpl_input_buffer\n    li a2, %d\n"
          "    li a7, 63\n    ecall\n    blez a0, kpl_input_end\n"
          "    li t1, 0\n    sw a0, 4(t0)\n"
          "kpl_input_ready:\n"
          "    la t2, kpl_input_buffer\n    add t2, t2, t1\n    lbu a0, 0(t2)\n"
          "    addi t1, t1, 1\n    sw t1, 0(t0)\n    jr t6\n"
          "kpl_input_end:\n    li a0, -1\n    jr t6\n", INPUT_BYTES);

  if (!readsInteger) return;

  emit("\nkpl_read_integer:\n    li t3, 0\n    li t4, 1\n"
       "kpl_integer_space:\n"
       "    jal t6, kpl_read_byte\n    bltz a0, kpl_io_error\n"
       "    li t5, 32\n    beq a0, t5, kpl_integer_space\n"
       "    addi t5, a0, -9\n    li t2, 4\n    bleu t5, t2, kpl_integer_space\n"
       "    li t5, 43\n    beq a0, t5, kpl_integer_read_start\n"
       "    li t5, 45\n    bne a0, t5, kpl_integer_first_digit\n    li t4, -1\n"
       "kpl_integer_read_start:\n    jal t6, kpl_read_byte\n"
       "kpl_integer_first_digit:\n"
       "    addi t5, a0, -48\n    li t2, 9\n    bgtu t5, t2, kpl_io_error\n"
       "kpl_integer_digits:\n"
       "    li t2, 10\n    mul t3, t3, t2\n    add t3, t3, t5\n"
       "    jal t6, kpl_read_byte\n    addi t5, a0, -48\n    li t2, 9\n"
       "    bleu t5, t2, kpl_integer_digits\n    bltz a0, kpl_integer_done\n"
       "    la t0, kpl_input_state\n    lw t1, 0(t0)\n"
       "    addi t1, t1, -1\n    sw t1, 0(t0)\n"
       "kpl_integer_done:\n    mul a0, t3, t4\n    ret\n");
}

int finishRiscv(void) {
  emit("\n.data\n"
       "kpl_stack_message: .asciz \"Runtime error: Stack overflow!\\n\"\n"
       "kpl_divide_message: .asciz \"Runtime error: Divide by zero!\\n\"\n");
  if (writesChar) emit("kpl_output_byte: .byte 0\n");
  if (readsInput) {
    fprintf(assembly, "kpl_io_message: .asciz \"Runtime error: IO error!\\n\"\n"
                      ".align 2\nkpl_input_state: .word 0, 0\n"
                      "kpl_input_buffer: .space %d\n", INPUT_BYTES);
  }

  emit("\n.text\n");
  if (readsInput) {
    emitInput();
    emit("\nkpl_io_error:\n    la a0, kpl_io_message\n    j kpl_runtime_error\n");
  }
  emit("\nkpl_divide_by_zero:\n    la a0, kpl_divide_message\n    j kpl_runtime_error\n"
       "kpl_stack_overflow:\n    la a0, kpl_stack_message\n"
       "kpl_runtime_error:\n    li a7, 4\n    ecall\n"
       "    li a0, 1\n    li a7, 93\n    ecall\n");
  return fflush(assembly) == 0 && !ferror(assembly) ? IO_SUCCESS : IO_ERROR;
}
