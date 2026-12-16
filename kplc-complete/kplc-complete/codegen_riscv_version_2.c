#include "codegen_riscv_version_2.h"
#include "reader.h"

#define STACK_WORDS 2048
#define WORD_BYTES 4
#define INPUT_BYTES 128
#define OPERAND_REGISTERS 3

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
 * top part of that stack, ordered from deepest to top in a ring of registers.
 */
static const char* const operandRegisters[OPERAND_REGISTERS] = {"t3", "t4", "t5"};
static int oldestOperandRegister; //vị trí của toán hạng sâu nhất trong nhóm đang giữ bằng thanh ghi
static int cachedOperands; //số toán hạng đang nằm trong nhóm

static void emit(const char* text) {
  fputs(text, assembly);
}

static const char* operandRegister(int index) {
  return operandRegisters[(oldestOperandRegister + index) % OPERAND_REGISTERS];
} //tìm tên thanh ghi vật lý từ vị trí logic của một toán hạng trong cache

static const char* readTop(const char* scratch) {
  if (cachedOperands) return operandRegister(cachedOperands - 1);
  fprintf(assembly, "    lw %s, 0(sp)\n", scratch);
  return scratch;
} //dùng thanh ghi nào để đọc giá trị ở đỉnh stack

static void flushOperands(void) {
  int i;

  for (i = 0; i < cachedOperands; i++) {
    fprintf(assembly, "    sw %s, %d(sp)\n", operandRegister(i),
            (cachedOperands - i - 1) * WORD_BYTES);
  }
  cachedOperands = 0;
}//đẩy tất cả các toán hạng trong cache xuống stack

void beginRiscv(FILE* out) {
  assembly = out;
  nextLabel = 0;
  readsInput = 0;
  readsInteger = 0;
  writesChar = 0;
  oldestOperandRegister = 0;
  cachedOperands = 0;

  fprintf(assembly,
          "# KPL V2: sp grows down, s0 is the current frame boundary.\n"
          "# s2 is the initial boundary, s3 is the stack limit.\n"
          "# t3-t5 cache the top operand slots within a block.\n"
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
  const char* condition = readTop("t0");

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
} //kiểm tra tràn stack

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
}//đẩy vào stack

static const char* peekOperand(void) {
  const char* value = readTop(operandRegister(0));
  if (cachedOperands == 0) cachedOperands = 1;
  return value;
}//lấy ra để đọc và sửa -> không xoá

static const char* popOperand(const char* scratch) {
  const char* value = readTop(scratch);

  if (cachedOperands) {
    cachedOperands--;
    if (cachedOperands == 0) {
      /* A following peek must keep this popped value available. */
      oldestOperandRegister = (oldestOperandRegister + 1) % OPERAND_REGISTERS;
      /*
      Giả sử cần tính 8 - 3. Số 3 là giá trị cache cuối cùng ở t3, còn 8 nằm trong bộ nhớ. Sau khi pop 3, hàm sinh phép trừ còn phải peek 8. Nếu peek cũng nạp 8 vào t3, số 3 sẽ bị ghi đè trước phép trừ. Xoay vòng sang t4 cho phép giữ cả hai giá trị đến khi sinh sub
      */
    }
  }
  emit("    addi sp, sp, 4\n");
  return value;
}//lấy ra để đọc và xoá khỏi stack

static void resizeStack(int words, int reserve) {
  int bytes;

  flushOperands();
  if (words < 0 || words > STACK_WORDS) {
    emit("    j kpl_stack_overflow\n");
    return;
  }
  bytes = (reserve ? -words : words) * WORD_BYTES; //Dành chỗ thì lấy dấu âm; trả chỗ thì lấy dấu dương.
  if (bytes >= -2048 && bytes <= 2047) {
    fprintf(assembly, "    addi sp, sp, %d\n", bytes);
  } else {
    fprintf(assembly, "    li t0, %d\n    add sp, sp, t0\n", bytes);
  }
  if (reserve) checkStack();
}//trả lại 1 vùng gồm nhiều word trên stack, hoặc cấp phát 1 vùng gồm nhiều word trên stack

void genINT(int words) { resizeStack(words, 1); }
void genDCT(int words) { resizeStack(words, 0); }

/* Each frame boundary is one word above its result slot.
 * At -8, -12 and -16 are the caller frame, saved ra and static link.
 */
static const char* emitScopeFrame(const Scope* target) {
  const Scope* current = symtab->currentScope;
  int level = 0;

  while (current != target) {
    current = current->outer;
    level++;
  }

  if (level == 0) {
    return "s0";
  } else if (level == 1) {
    emit("    lw t0, -16(s0)\n");
  } else {
    RiscvLabel step = genNewLabel();
    fprintf(assembly, "    mv t0, s0\n    li t1, %d\n", level);
    emitLabel(step);
    fprintf(assembly, "    lw t0, -16(t0)\n    addi t1, t1, -1\n"
                      "    bnez t1, kpl_L_%d\n", step);
  }
  return "t0";
}//tìm frame chứa phạm vi target rồi trả về tên thanh ghi chứa mốc frame đó

/* Address values live on the stack as word indices, so array strides
 * from the parser can be added directly. Index i lives at s2 - 4*i - 4.
 */
static void genFrameAddress(const Scope* scope, int offset) {
  const char* base = emitScopeFrame(scope);
  const char* value = pushOperand();
  //chỉ_số_word = (s2 - base) / 4 + offset
  fprintf(assembly, "    sub %s, s2, %s\n    srli %s, %s, 2\n",
          value, base, value, value);
  if (offset >= -2048 && offset <= 2047) {
    fprintf(assembly, "    addi %s, %s, %d\n", value, value, offset);
  } else {
    fprintf(assembly, "    li t1, %d\n    add %s, %s, t1\n", offset, value, value);
  }
}//đẩy địa chỉ theo quy ước KPL(chỉ số word) của một ô trong frame lên stack
/*
Ví dụ s2 = 1000, base = 960, offset = 2. Hàm đẩy (1000 - 960)/4 + 2 = 12. Địa chỉ byte của ô này là 1000 - 4×12 - 4 = 948
*/
static void genFrameValue(const Scope* scope, int offset) {
  const char* base = emitScopeFrame(scope);
  const char* value = pushOperand();
  //đọc đúng ô ở base - 4*offset - 4
  if (offset >= 0 && offset < 512) {
    fprintf(assembly, "    lw %s, %d(%s)\n", value, -(offset + 1) * WORD_BYTES, base);
  } else {
    fprintf(assembly, "    li t1, %d\n    slli t1, t1, 2\n"
                      "    sub t0, %s, t1\n    lw %s, -4(t0)\n", offset, base, value);
  }
}//đọc nội dung của một ô trong frame và đẩy giá trị đọc được lên stack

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
}//Offset 0 là ô kết quả tại -4(base)

void genLC(int constant) {
  const char* value = pushOperand();
  fprintf(assembly, "    li %s, %d\n", value, constant);
}//đẩy const lên stack

/* Convert a word index to a byte address for a load or store. */
static void emitIndirect(const char* operation, const char* index, const char* value) {
  fprintf(assembly, "    slli t0, %s, 2\n    sub t0, s2, t0\n    %s %s, -4(t0)\n",
          index, operation, value);
}//Đổi chỉ số word KPL thành địa chỉ byte

void genLI(void) {
  const char* address = peekOperand();
  emitIndirect("lw", address, address);
}//thay địa chỉ ở đỉnh stack bằng giá trị tại địa chỉ đó

void genST(void) {
  const char* value = popOperand("t1");
  const char* address = popOperand("t0");
  emitIndirect("sw", address, value);
}//ghi giá trị vào địa chỉ đích

void genCV(void) {
  const char* value = peekOperand();
  const char* copy = pushOperand();
  fprintf(assembly, "    mv %s, %s\n", copy, value);
}//Nhân đôi giá trị đỉnh stack

void genNEG(void) {
  const char* value = peekOperand();
  fprintf(assembly, "    neg %s, %s\n", value, value);
}//Đổi dấu toán hạng đỉnh stack

static const char* genBinary(const char* operation, int reverse) {
  const char* right = popOperand("t1");
  const char* left = peekOperand();

  fprintf(assembly, "    %s %s, %s, %s\n", operation, left,
          reverse ? right : left, reverse ? left : right);
  return left;
} //Lấy hai toán hạng trên cùng, thực hiện phép toán, rồi để lại một kết quả trên stack

void genAD(void) { genBinary("add", 0); }
void genSB(void) { genBinary("sub", 0); }
void genML(void) { genBinary("mul", 0); }
void genLT(void) { genBinary("slt", 0); }
void genGT(void) { genBinary("slt", 1); }

static void genEquality(const char* test) {
  const char* value = genBinary("xor", 0);
  fprintf(assembly, "    %s %s, %s\n", test, value, value);
}//kiểm tra bằng hoặc khác nhau.Hai số = nhau thì xor = 0

void genEQ(void) { genEquality("seqz"); }
void genNE(void) { genEquality("snez"); }

static void genNotLess(int reverse) {
  const char* value = genBinary("slt", reverse);
  fprintf(assembly, "    xori %s, %s, 1\n", value, value);
}

void genGE(void) { genNotLess(0); }//!(left < right)
void genLE(void) { genNotLess(1); }//!(right < left)

void genDV(void) {
  RiscvLabel ok = genNewLabel();
  const char* right = popOperand("t1");
  const char* left = peekOperand();

  fprintf(assembly, "    bnez %s, kpl_L_%d\n    j kpl_divide_by_zero\n", right, ok);
  emitLabel(ok);
  fprintf(assembly, "    div %s, %s, %s\n", left, left, right);
}//chia số nguyên có dấu

void genRoutineEntry(RiscvLabel label) {
  genPlaceLabel(label);
  emit("    sw ra, -12(s0)\n");
}//phần đầu khi đi vào một hàm hoặc thủ tục KPL

static void genCall(const Scope* parent, RiscvLabel entry) {
  const char* frame;

  flushOperands();
  frame = emitScopeFrame(parent);
  fprintf(assembly, "    sw s0, -8(sp)\n    sw %s, -16(sp)\n    mv s0, sp\n"
                    "    jal kpl_L_%d\n", frame, entry);
}//Chuẩn bị hai liên kết của frame mới, đổi s0 và nhảy vào routine được gọi

void genProcedureCall(Object* procedure) {
  genCall(procedure->procAttrs->scope->outer, procedure->procAttrs->codeAddress);
}//gọi đến một thủ tục KPL

void genFunctionCall(Object* function) {
  genCall(function->funcAttrs->scope->outer, function->funcAttrs->codeAddress);
}//gọi đến một hàm KPL

static void genReturn(const char* restoreStack) {
  flushOperands();
  emit("    lw ra, -12(s0)\n");
  emit(restoreStack);
  emit("    lw s0, -8(s0)\n    ret\n");
}//phần kết thúc chung cho hàm và thủ tục

void genEP(void) { genReturn("    mv sp, s0\n"); }//Kết thúc thủ tục,đưa sp về mốc frame
void genEF(void) { genReturn("    addi sp, s0, -4\n"); }//Kết thúc hàm,đặt sp đúng vào ô kết quả

void genHL(void) {
  emit("    li a0, 0\n    li a7, 93\n    ecall\n");
}//lệnh kết thúc chương trình

int isPredefinedProcedure(Object* procedure) {
  return procedure == writeiProcedure || procedure == writecProcedure ||
         procedure == writelnProcedure;
}//Kiểm tra một đối tượng có phải thủ tục xuất có sẵn hay không

int isPredefinedFunction(Object* function) {
  return function == readiFunction || function == readcFunction;
}//Kiểm tra một đối tượng có phải hàm nhập có sẵn hay không

void genPredefinedProcedureCall(Object* procedure) {
  if (procedure == writeiProcedure) {
    const int inRegister = cachedOperands > 0;
    const char* value = popOperand("a0");
    if (inRegister) fprintf(assembly, "    mv a0, %s\n", value);
    emit("    li a7, 1\n    ecall\n");
  } else if (procedure == writecProcedure) {
    const char* value = popOperand("t0");
    writesChar = 1;
    fprintf(assembly, "    la a1, kpl_output_byte\n    sb %s, 0(a1)\n"
                      "    li a0, 1\n    li a2, 1\n    li a7, 64\n    ecall\n", value);
  } else {
    emit("    li a0, 10\n    li a7, 11\n    ecall\n");
  }
}//Sinh mã cho ba thao tác xuất: in số nguyên, in ký tự, xuống dòng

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
    emit("    slli a0, a0, 24\n    srai a0, a0, 24\n");//mở rộng dấu của byte thấp thành số 32 bit
  }
  value = pushOperand();
  fprintf(assembly, "    mv %s, a0\n", value);
}//Sinh lời gọi đọc một số nguyên hoặc một ký tự, rồi đẩy giá trị đọc được lên stack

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
/*
la t0, kpl_input_state lấy địa chỉ trạng thái. lw t1, 0(t0) đọc chỉ số hiện tại. lw t2, 4(t0) đọc số byte hợp lệ.
bltu t1, t2, kpl_input_ready: nếu chỉ số còn nhỏ hơn số byte hợp lệ, trong bộ đệm vẫn còn dữ liệu, chuyển thẳng tới đoạn lấy byte.
Khi bộ đệm đã hết, a0 = 0 chọn đầu vào chuẩn, a1 nhận địa chỉ bộ đệm, a2 = 128 là số byte tối đa muốn đọc.
a7 = 63 chọn dịch vụ đọc. Sau ecall, a0 chứa số byte đọc được. blez a0, kpl_input_end xử lý trường hợp số byte bằng 0 hoặc âm
li t1, 0 bắt đầu đọc lô dữ liệu mới từ đầu. sw a0, 4(t0) lưu số byte thực tế vừa nhận.
Đặt nhãn kpl_input_ready. Cả trường hợp còn dữ liệu cũ và vừa nạp dữ liệu mới đều tới đây.
la t2, kpl_input_buffer lấy địa chỉ đầu bộ đệm. add t2, t2, t1 cộng chỉ số byte. lbu a0, 0(t2) lấy một byte không dấu, cho kết quả từ 0 đến 255.
Tăng chỉ số lên 1, ghi lại nó vào ô trạng thái đầu tiên, rồi jr t6 trở về nơi gọi.
Tại kpl_input_end, đặt a0 = -1 để báo hết dữ liệu hoặc lỗi, sau đó jr t6. INPUT_BYTES ở cuối dòng là đối số thay cho %d ở dòng 398.
*/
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
/*
Đặt nhãn kpl_read_integer. t3 = 0 là giá trị tích lũy. t4 = 1 là dấu mặc định, tức số dương.
Đặt nhãn kpl_integer_space cho vòng bỏ qua khoảng trắng.
Gọi đọc một byte qua t6. Nếu a0 < 0 ngay khi vẫn đang tìm đầu một số, nhảy báo lỗi I/O.
So với 32, mã ASCII của dấu cách. Nếu bằng thì quay lại đọc byte tiếp.
Tính t5 = a0 - 9, đặt t2 = 4, rồi kiểm tra không dấu t5 <= 4. Điều kiện này nhận các mã từ 9 tới 13, gồm tab và xuống dòng. Nếu gặp thì tiếp tục bỏ qua.
So byte vừa đọc với 43, mã '+'. Nếu đúng, nhảy tới đoạn đọc ký tự sau dấu.
So với 45, mã '-'. Nếu khác thì byte hiện tại phải là chữ số đầu. Nếu bằng thì đặt t4 = -1, rồi đi tiếp xuống dòng 415.
kpl_integer_read_start gọi đọc thêm một byte sau dấu + hoặc -.
Đặt nhãn kpl_integer_first_digit để kiểm tra chữ số đầu tiên.
t5 = a0 - 48 vì '0' có mã 48. Kiểm tra không dấu t5 > 9; nếu đúng thì ký tự nằm ngoài '0'..'9', nhảy báo lỗi. Ví dụ '7' - '0' = 7.
Đặt nhãn đầu vòng ghép chữ số.
li t2, 10, mul t3, t3, t2, add t3, t3, t5 thực hiện t3 = t3 × 10 + chữ_số. Ví dụ đã có 12, đọc 3 thì thành 123.
Đọc thêm byte, trừ 48 để thử đổi nó thành chữ số, rồi đặt ngưỡng kiểm tra 9.
Nếu kết quả không dấu <= 9, quay lại ghép chữ số tiếp theo. Nếu a0 < 0, đã hết dữ liệu sau khi đọc được một số hợp lệ, nên chuyển đến hoàn tất.
Nếu byte vừa đọc là một ký tự thật nhưng không phải chữ số, lấy địa chỉ trạng thái và đọc chỉ số bộ đệm.
Giảm chỉ số đi 1 rồi lưu lại. Vì đoạn đọc byte đã tăng chỉ số, thao tác này trả lại ký tự vừa đọc thừa. Nhờ vậy readc tiếp theo có thể lấy được 'X' trong ví dụ.
mul a0, t3, t4 nhân trị tuyệt đối với dấu. ret trở về địa chỉ trong ra, mang theo kết quả ở a0.
*/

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
}//Sinh vùng dữ liệu, các đoạn xử lý lỗi và phần hỗ trợ nhập cần thiết


/*
Ví dụ x := 7 - 2
cache ban đầu rỗng và vòng thanh ghi bắt đầu ở t3
genVariableAddress(x)	[địa_chỉ_x]	Tính chỉ số word của x, giữ ở t3
genLC(7)	[địa_chỉ_x, 7]	Dành ô mới, nạp 7 vào t4
genLC(2)	[địa_chỉ_x, 7, 2]	Dành ô mới, nạp 2 vào t5
genSB()	[địa_chỉ_x, 5] Pop toán hạng phải ở t5, peek toán hạng trái ở t4, sinh sub t4, t4, t5
genST()	[]	Pop giá trị 5, pop địa chỉ x, đổi chỉ số word thành địa chỉ byte rồi sinh sw để ghi 5 vào x
*/