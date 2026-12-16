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
    j kpl_L_0
kpl_L_1:
    sw ra, -12(s0)
    addi sp, sp, -20
    bgeu sp, s3, kpl_L_2
    j kpl_stack_overflow
kpl_L_2:
    lw ra, -12(s0)
    addi sp, s0, -4
    lw s0, -8(s0)
    ret
kpl_L_0:
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_3
    j kpl_stack_overflow
kpl_L_3:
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
