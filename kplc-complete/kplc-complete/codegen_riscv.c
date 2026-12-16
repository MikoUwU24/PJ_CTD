#include <stdlib.h>

#include "codegen_riscv.h"
#include "codegen.h"
#include "reader.h"

#define STACK_WORDS 2048
#define WORD_BYTES 4
#define INPUT_BYTES 128

extern CodeBlock* codeBlock;

//s0	Frame Pointer
//s1	Stack Pointer, trỏ đến ô trống tiếp theo
//s2	Địa chỉ cơ sở vùng nhớ KPL

static const char* const opNames[] = {
  "LA", "LV", "LC", "LI", "INT", "DCT", "J", "FJ", "HL", "ST",
  "CALL", "EP", "EF", "RC", "RI", "WRC", "WRI", "WLN", "AD", "SB",
  "ML", "DV", "NEG", "CV", "EQ", "NE", "GT", "GE", "LT", "LE"
};

static void emitStackCheck(FILE* out, int pc) {
  fprintf(out, "    bgeu s3, s1, kpl_stack_ok_%d\n"
               "    j kpl_stack_overflow\n"
               "kpl_stack_ok_%d:\n", pc, pc);
} //check stack con cho khong

/* s1 points just past the top item. */
static void emitPush(FILE* out, int pc, const char* reg) {
  fputs("    addi s1, s1, 4\n", out);
  emitStackCheck(out, pc);
  fprintf(out, "    sw %s, -4(s1)\n", reg);
} //day du lieu vao ngan xep

/* Put the frame of the requested lexical scope in t0. */
static void emitScopeFrame(FILE* out, int pc, int level) {
  if (level == 0) {
    fputs("    mv t0, s0\n", out);
  } else if (level == 1) {
    fputs("    lw t0, 12(s0)\n", out);
  } else {
    fprintf(out, "    mv t0, s0\n"
                 "    li t1, %d\n"
                 "kpl_static_step_%d:\n"
                 "    lw t0, 12(t0)\n"
                 "    addi t1, t1, -1\n"
                 "    bnez t1, kpl_static_step_%d\n", level, pc, pc);
  }
} //tim scopeframe theo pham vi

static void emitFrameAccess(FILE* out, int pc, const Instruction* inst) {
  emitScopeFrame(out, pc, inst->p);
  fprintf(out, "    li t1, %d\n"
               "    slli t1, t1, 2\n"
               "    add t0, t0, t1\n", inst->q);
  if (inst->op == OP_LA) {
    /* Store a word index so KPL array offsets can be added unchanged. */
    fputs("    sub t0, t0, s2\n    srli t0, t0, 2\n", out);
  } else {
    fputs("    lw t0, 0(t0)\n", out);
  }
  emitPush(out, pc, "t0");
} //xu li LA va LV, tim dia chi cua bien va day vao stack

static void emitStackAdjustment(FILE* out, int pc, const Instruction* inst) {
  if (inst->q < 0 || inst->q > STACK_WORDS) {
    fputs("    j kpl_stack_overflow\n", out);
    return;
  }

  fprintf(out, "    li t0, %d\n", inst->q * WORD_BYTES);
  if (inst->op == OP_INT) {
    fputs("    add s1, s1, t0\n", out);
    emitStackCheck(out, pc);
  } else {
    fputs("    sub s1, s1, t0\n", out);
  }
} //xu li INT va DCT, dieu chinh stack pointer

static void emitReturn(FILE* out, enum OpCode op) {
  fputs("    lw ra, 8(s0)\n", out);
  if (op == OP_EF) {
    fputs("    addi s1, s0, 4\n", out);
  } else {
    fputs("    mv s1, s0\n", out);
  }
  fputs("    lw s0, 4(s0)\n    ret\n", out);
} //xu li EP va EF, tra ve dia chi cua ham goi va dieu chinh stack pointer

static void emitBinary(FILE* out, int pc, enum OpCode op) {
  /* t0 is the left operand and t1 is the right operand. */
  fputs("    lw t0, -8(s1)\n    lw t1, -4(s1)\n    addi s1, s1, -4\n", out);
  switch (op) {
  case OP_AD: fputs("    add t0, t0, t1\n", out); break;
  case OP_SB: fputs("    sub t0, t0, t1\n", out); break;
  case OP_ML: fputs("    mul t0, t0, t1\n", out); break;
  case OP_DV:
    fprintf(out, "    bnez t1, kpl_div_ok_%d\n"
                 "    j kpl_divide_by_zero\n"
                 "kpl_div_ok_%d:\n"
                 "    div t0, t0, t1\n", pc, pc);
    break;
  case OP_EQ: fputs("    xor t0, t0, t1\n    seqz t0, t0\n", out); break; //2 so bang nhau thi xor ra 0, seqz tra ve 1 neu t0 = 0
  case OP_NE: fputs("    xor t0, t0, t1\n    snez t0, t0\n", out); break; 
  case OP_LT: fputs("    slt t0, t0, t1\n", out); break;
  case OP_GT: fputs("    slt t0, t1, t0\n", out); break;
  case OP_GE: fputs("    slt t0, t0, t1\n    xori t0, t0, 1\n", out); break; 
  case OP_LE: fputs("    slt t0, t1, t0\n    xori t0, t0, 1\n", out); break;
  default: break;
  }
  fputs("    sw t0, -4(s1)\n", out);
} //xu li cac phep toan 2 ngoi, lay 2 gia tri tren stack, thuc hien phep toan va day ket qua vao stack


static void emitInstruction(FILE* out, int pc, const Instruction* inst) {
  switch (inst->op) {
  case OP_LA:
  case OP_LV:
    emitFrameAccess(out, pc, inst);
    break;
  case OP_LC:
    fprintf(out, "    li t0, %d\n", inst->q);
    emitPush(out, pc, "t0");
    break;
  case OP_LI:
    fputs("    lw t0, -4(s1)\n"
          "    slli t0, t0, 2\n"
          "    add t0, s2, t0\n"
          "    lw t0, 0(t0)\n"
          "    sw t0, -4(s1)\n", out);
    break;
  case OP_ST:
    fputs("    lw t0, -8(s1)\n"
          "    lw t1, -4(s1)\n"
          "    slli t0, t0, 2\n"
          "    add t0, s2, t0\n"
          "    sw t1, 0(t0)\n"
          "    addi s1, s1, -8\n", out);
    break;
  case OP_INT:
  case OP_DCT:
    emitStackAdjustment(out, pc, inst);
    break;
  case OP_J:
    fprintf(out, "    j kpl_L_%d\n", inst->q);
    break;
  case OP_FJ:
    /* Only J needs to reach the potentially distant destination. */
    fprintf(out, "    lw t0, -4(s1)\n"
                 "    addi s1, s1, -4\n"
                 "    bnez t0, kpl_branch_skip_%d\n"
                 "    j kpl_L_%d\n"
                 "kpl_branch_skip_%d:\n", pc, inst->q, pc);
    break;
  case OP_HL:
    fputs("    li a0, 0\n    li a7, 93\n    ecall\n", out);
    break;
  case OP_CALL:
    emitScopeFrame(out, pc, inst->p);
    fprintf(out, "    sw s0, 4(s1)\n"
                 "    sw t0, 12(s1)\n"
                 "    mv s0, s1\n"
                 "    jal kpl_L_%d\n", inst->q);
    break;
  case OP_EP:
  case OP_EF:
    emitReturn(out, inst->op);
    break;
  case OP_RC:
    fprintf(out, "    jal kpl_read_byte\n"
                 "    bgez a0, kpl_char_ok_%d\n"
                 "    j kpl_io_error\n"
                 "kpl_char_ok_%d:\n"
                 "    slli a0, a0, 24\n" // ki tu 8bit -> thanh ghi 32bit, dich trai 24 bit(mo rong)
                 "    srai a0, a0, 24\n", pc, pc);
    emitPush(out, pc, "a0");
    break;
  case OP_RI:
    fputs("    jal kpl_read_integer\n", out);
    emitPush(out, pc, "a0");
    break;
  case OP_WRC:
    fputs("    lw t0, -4(s1)\n"
          "    addi s1, s1, -4\n"
          "    la a1, kpl_output_byte\n"
          "    sb t0, 0(a1)\n"
          "    li a0, 1\n"
          "    li a2, 1\n"
          "    li a7, 64\n"
          "    ecall\n", out);
    break;
  case OP_WRI:
    fputs("    lw a0, -4(s1)\n"
          "    addi s1, s1, -4\n"
          "    li a7, 1\n"
          "    ecall\n", out);
    break;
  case OP_WLN:
    fputs("    li a0, 10\n    li a7, 11\n    ecall\n", out);
    break;
  case OP_NEG:
    fputs("    lw t0, -4(s1)\n    neg t0, t0\n    sw t0, -4(s1)\n", out);
    break;
  case OP_CV: //copy
    fputs("    lw t0, -4(s1)\n", out);
    emitPush(out, pc, "t0");
    break;
  case OP_AD: case OP_SB: case OP_ML: case OP_DV:
  case OP_EQ: case OP_NE: case OP_GT: case OP_GE: case OP_LT: case OP_LE:
    emitBinary(out, pc, inst->op);
    break;
  default: break;
  }
}

static void emitInputRuntime(FILE* out, int readInteger) {
  /*
   * Read one unsigned byte into a0, or return -1 at EOF. Only t0-t2
   * and a0-a2/a7 are used so the integer reader can keep its accumulator.
   */
  fprintf(out, "\n# Get the next byte from stdin, refilling the buffer when empty.\n"
               "kpl_read_byte:\n"
               "    la t0, kpl_input_state\n"
               "    lw t1, 0(t0)\n"
               "    lw t2, 4(t0)\n"
               "    bltu t1, t2, kpl_input_ready\n" // Kiểm tra buffer còn dữ liệu không
               "    li a0, 0\n"
               "    la a1, kpl_input_buffer\n"
               "    li a2, %d\n"
               "    li a7, 63\n"
               "    ecall\n" // Nếu buffer hết dữ liệu thì đọc thêm
               "    blez a0, kpl_input_end\n" // số byte thực tế đọc được hoặc giá trị báo lỗi.
               "    li t1, 0\n"
               "    sw a0, 4(t0)\n"
               "kpl_input_ready:\n" //Lấy một byte từ buffer
               "    la t2, kpl_input_buffer\n"
               "    add t2, t2, t1\n"
               "    lbu a0, 0(t2)\n"
               "    addi t1, t1, 1\n"
               "    sw t1, 0(t0)\n"
               "    ret\n"
               "kpl_input_end:\n" //Xử lý khi hết dữ liệu
               "    li a0, -1\n"
               "    ret\n", INPUT_BYTES);
  if (!readInteger) return;

  /* Match scanf("%d"): skip ASCII whitespace and leave the first
     non-digit after the integer for a later READC or READI. */
  fputs("\n# READI: skip whitespace, read sign and digits, put back the delimiter.\n"
        "kpl_read_integer:\n"
        "    addi sp, sp, -16\n"
        "    sw ra, 12(sp)\n"
        "    li t3, 0\n" // result = 0
        "    li t4, 1\n" // sign = 1
        "kpl_integer_space:\n"
        "    jal kpl_read_byte\n"
        "    bltz a0, kpl_io_error\n"
        "    li t5, 32\n"
        "    beq a0, t5, kpl_integer_space\n"
        "    addi t5, a0, -9\n" 
        /*9	Tab \t
        10	Xuống dòng \n
        11	Vertical tab
        12	Form feed
        13	Carriage return \r*/
        "    li t6, 4\n"
        "    bleu t5, t6, kpl_integer_space\n"
        /*while (c == 32 || (c >= 9 && c <= 13)) {
               c = readByte();
        }*/
        "    li t5, 43\n" // 43	+	Plus sign
        "    beq a0, t5, kpl_integer_read_start\n"
        "    li t5, 45\n" // 45	-	Minus sign
        "    bne a0, t5, kpl_integer_first_digit\n"
        "    li t4, -1\n"
        "kpl_integer_read_start:\n"
        "    jal kpl_read_byte\n"
        "kpl_integer_first_digit:\n"
        "    addi t5, a0, -48\n" //Chuyển ký tự thành giá trị số
        "    li t6, 9\n"
        "    bgtu t5, t6, kpl_io_error\n"
        "kpl_integer_digits:\n"
        "    li t6, 10\n"
        "    mul t3, t3, t6\n"
        "    add t3, t3, t5\n"
        "    jal kpl_read_byte\n"
        "    addi t5, a0, -48\n"
        "    li t6, 9\n"
        "    bleu t5, t6, kpl_integer_digits\n"
        "    bltz a0, kpl_integer_done\n"
        "    la t0, kpl_input_state\n"
        "    lw t1, 0(t0)\n"
        "    addi t1, t1, -1\n" //Khi đọc đến 'A'-> số nguyên đã kết thúc. Nhưng nếu bỏ luôn ký tự 'A', lần gọi READC tiếp theo sẽ không đọc được ký tự đó. Do đó phải giảm pos đi 1
        "    sw t1, 0(t0)\n"
        "kpl_integer_done:\n"
        "    mul a0, t3, t4\n"
        "    lw ra, 12(sp)\n"
        "    addi sp, sp, 16\n"
        "    ret\n", out);
}

static void emitProgramStart(FILE* out, int readsInput, int readInteger, int writeChar) {
  /* The VM has spare slots for CALL to write the links before the
     callee checks the new frame size. */
  fprintf(out, "# KPL to RV32IM for RARS. s0: frame, s1: next stack word,\n"
               "# s2: stack base, s3: stack limit. KPL addresses are word indices.\n"
               ".data\n"
               ".align 2\n"
               "kpl_stack: .space %d\n"
               "kpl_stack_limit: .space %d\n",
          STACK_WORDS * WORD_BYTES, RESERVED_WORDS * WORD_BYTES);
  fputs("kpl_stack_message: .asciz \"Runtime error: Stack overflow!\\n\"\n"
        "kpl_divide_message: .asciz \"Runtime error: Divide by zero!\\n\"\n", out);
  //.asciz: khai báo một chuỗi ký tự, được sử dụng để lưu trữ thông báo lỗi
        if (readsInput) {
    fprintf(out, "kpl_io_message: .asciz \"Runtime error: IO error!\\n\"\n"
                 ".align 2\n"
                 "kpl_input_state: .word 0, 0\n" // pos, size
                 "kpl_input_buffer: .space %d\n", INPUT_BYTES);
  }
  if (writeChar) fputs("kpl_output_byte: .byte 0\n", out);
  fputs("\n.text\n" //Đánh dấu phần chứa các lệnh thực thi của chương trình
        ".globl main\n"
        "main:\n"
        "    la s2, kpl_stack\n"
        "    la s3, kpl_stack_limit\n"
        "    mv s0, s2\n"
        "    mv s1, s2\n", out);
  if (readInteger) fputs("    andi sp, sp, -16\n", out);
}

static void emitRuntimeErrors(FILE* out, int readsInput) {
  if (readsInput) {
    fputs("\nkpl_io_error:\n    la a0, kpl_io_message\n    j kpl_runtime_error\n", out);
  }
  fputs("\nkpl_divide_by_zero:\n    la a0, kpl_divide_message\n    j kpl_runtime_error\n"
        "kpl_stack_overflow:\n    la a0, kpl_stack_message\n"
        "kpl_runtime_error:\n"
        "    li a7, 4\n"
        "    ecall\n"
        "    li a0, 1\n"
        "    li a7, 93\n"
        "    ecall\n", out);
}

int writeRiscvCode(FILE* out) {
  const Instruction* inst;
  unsigned char* called;
  int codeSize;
  int pc;
  int readsInput = 0;
  int readInteger = 0;
  int writeChar = 0;

  if (out == NULL || codeBlock == NULL || codeBlock->codeSize == 0) return IO_ERROR;
  codeSize = codeBlock->codeSize;
  if (codeBlock->code[codeSize - 1].op != OP_HL) return IO_ERROR;

  called = calloc(codeSize, sizeof(*called));
  if (called == NULL) return IO_ERROR;
  for (pc = 0; pc < codeSize; pc++) {
    inst = &codeBlock->code[pc];
    if (inst->op < OP_LA || inst->op > OP_LE ||
        ((inst->op == OP_J || inst->op == OP_FJ || inst->op == OP_CALL) &&
         (inst->q < 0 || inst->q >= codeSize))) { //Kiểm tra opcode và Kiểm tra địa chỉ nhảy
      free(called);
      return IO_ERROR;
    }
    if (inst->op == OP_CALL) called[inst->q] = 1;
    //kiểm tra xem chương trình có cần các tài nguyên nhập xuất hay không
    if (inst->op == OP_RC || inst->op == OP_RI) readsInput = 1;
    if (inst->op == OP_RI) readInteger = 1;
    if (inst->op == OP_WRC) writeChar = 1; 
  }

  emitProgramStart(out, readsInput, readInteger, writeChar);
  //Sinh mã assembly
  for (pc = 0; pc < codeSize; pc++) {
    inst = &codeBlock->code[pc];
    fprintf(out, "kpl_L_%d: # %s\n", pc, opNames[inst->op]); // Tạo nhãn cho mỗi lệnh
    /* Saving ra on entry makes it safe to call functions and helpers. */
    if (called[pc]) fputs("    sw ra, 8(s0)\n", out); // Lưu Return Address tại đầu hàm
    emitInstruction(out, pc, inst);
  }
  // Sinh các hàm runtime nhập liệu
  if (readsInput) emitInputRuntime(out, readInteger);
  emitRuntimeErrors(out, readsInput);
  free(called);

  return ferror(out) ? IO_ERROR : IO_SUCCESS; //kiểm tra xem stream ghi file có xảy ra lỗi hay không.
}
