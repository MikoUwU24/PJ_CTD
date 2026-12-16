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
    addi sp, sp, -24
    bgeu sp, s3, kpl_L_2
    j kpl_stack_overflow
kpl_L_2:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_3
    j kpl_stack_overflow
kpl_L_3:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 0
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    li t4, 10
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t3, 2
    sub ra, s2, ra
    sw t4, -4(ra)
    lw ra, -12(s0)
    addi sp, s0, -4
    lw s0, -8(s0)
    ret
kpl_L_5:
    sw ra, -12(s0)
    addi sp, sp, -64
    bgeu sp, s3, kpl_L_6
    j kpl_stack_overflow
kpl_L_6:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_7
    j kpl_stack_overflow
kpl_L_7:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 15
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_8
    j kpl_stack_overflow
kpl_L_8:
    li t4, 97
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t3, 2
    sub ra, s2, ra
    sw t4, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_9
    j kpl_stack_overflow
kpl_L_9:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 4
    sw t4, 0(sp)
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    li t3, 10
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 15
    sw t3, 4(sp)
    sw t4, 0(sp)
    addi sp, sp, 24
    lw ra, -16(s0)
    sw s0, -8(sp)
    sw ra, -16(sp)
    mv s0, sp
    jal kpl_L_1
    lw t1, 0(sp)
    addi sp, sp, 4
    lw ra, 0(sp)
    addi sp, sp, 4
    slli ra, ra, 2
    sub ra, s2, ra
    sw t1, -4(ra)
    lw ra, -12(s0)
    mv sp, s0
    lw s0, -8(s0)
    ret
kpl_L_0:
    addi sp, sp, -420
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_14
    j kpl_stack_overflow
kpl_L_14:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_15
    j kpl_stack_overflow
kpl_L_15:
    li t3, 10
    sw t3, 0(sp)
    addi sp, sp, 20
    sw s0, -8(sp)
    sw s0, -16(sp)
    mv s0, sp
    jal kpl_L_5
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
