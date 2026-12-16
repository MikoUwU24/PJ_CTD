# KPL V3: sp grows down, s0 is the current frame boundary.
# s2 is the initial boundary, s3 is the stack limit.
# 24 operand registers (t3-s11) cache the top operand slots within a block.
.text
.globl main
main:
    andi sp, sp, -16
    mv s2, sp
    mv s0, sp
    li t0, 8192
    sub s3, sp, t0
    addi sp, sp, -20
    bgeu sp, s3, kpl_L_0
    j kpl_stack_overflow
kpl_L_0:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_3
    j kpl_stack_overflow
kpl_L_3:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_5
    j kpl_stack_overflow
kpl_L_5:
    li t5, 1
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t4, 2
    sub ra, s2, ra
    sw t5, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_6
    j kpl_stack_overflow
kpl_L_6:
    mv t4, t3
    slli ra, t4, 2
    sub ra, s2, ra
    lw t4, -4(ra)
    sw t3, 4(sp)
    sw t4, 0(sp)
kpl_L_1:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_7
    j kpl_stack_overflow
kpl_L_7:
    li t3, 7
    addi sp, sp, 4
    lw t4, 0(sp)
    slt t4, t3, t4
    xori t4, t4, 1
    sw t4, 0(sp)
    addi sp, sp, 4
    bnez t4, kpl_L_8
    j kpl_L_2
kpl_L_8:
    li a0, 10
    li a7, 11
    ecall
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_9
    j kpl_stack_overflow
kpl_L_9:
    lw t3, -20(s0)
    addi sp, sp, 4
    mv a0, t3
    li a7, 1
    ecall
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    mv a3, t5
    slli ra, a3, 2
    sub ra, s2, ra
    lw a3, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    li a4, 1
    addi sp, sp, 4
    add a3, a3, a4
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t5, 2
    sub ra, s2, ra
    sw a3, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    mv t5, t4
    slli ra, t5, 2
    sub ra, s2, ra
    lw t5, -4(ra)
    sw t4, 4(sp)
    sw t5, 0(sp)
    j kpl_L_1
kpl_L_2:
    addi sp, sp, 4
    li a0, 0
    li a7, 93
    ecall

.data
kpl_stack_message: .asciz "Runtime error: Stack overflow!\n"
kpl_divide_message: .asciz "Runtime error: Divide by zero!\n"

.text

kpl_divide_by_zero:
    la a0, kpl_divide_message
    j kpl_runtime_error
kpl_stack_overflow:
    la a0, kpl_stack_message
kpl_runtime_error:
    li a7, 4
    ecall
    li a0, 1
    li a7, 93
    ecall
