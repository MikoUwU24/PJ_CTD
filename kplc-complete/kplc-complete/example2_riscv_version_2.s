# KPL V2: sp grows down, s0 is the current frame boundary.
# s2 is the initial boundary, s3 is the stack limit.
# t3-t5 cache the top operand slots within a block.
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
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    lw t3, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_5
    j kpl_stack_overflow
kpl_L_5:
    li t4, 0
    addi sp, sp, 4
    xor t3, t3, t4
    seqz t3, t3
    sw t3, 0(sp)
    addi sp, sp, 4
    bnez t3, kpl_L_6
    j kpl_L_3
kpl_L_6:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_7
    j kpl_stack_overflow
kpl_L_7:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 0
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_8
    j kpl_stack_overflow
kpl_L_8:
    li t4, 1
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    j kpl_L_9
kpl_L_3:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 0
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    lw t5, -20(s0)
    sw t4, 4(sp)
    sw t5, 0(sp)
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    lw t4, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_14
    j kpl_stack_overflow
kpl_L_14:
    li t5, 1
    addi sp, sp, 4
    sub t4, t4, t5
    sw t4, 0(sp)
    addi sp, sp, 20
    lw t0, -16(s0)
    sw s0, -8(sp)
    sw t0, -16(sp)
    mv s0, sp
    jal kpl_L_1
    lw t1, 0(sp)
    addi sp, sp, 4
    lw t4, 0(sp)
    mul t4, t4, t1
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t4, -4(t0)
kpl_L_9:
    lw ra, -12(s0)
    addi sp, s0, -4
    lw s0, -8(s0)
    ret
kpl_L_0:
    addi sp, sp, -20
    bgeu sp, s3, kpl_L_15
    j kpl_stack_overflow
kpl_L_15:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_18
    j kpl_stack_overflow
kpl_L_18:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_19
    j kpl_stack_overflow
kpl_L_19:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_20
    j kpl_stack_overflow
kpl_L_20:
    li t4, 1
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_21
    j kpl_stack_overflow
kpl_L_21:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
kpl_L_16:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_22
    j kpl_stack_overflow
kpl_L_22:
    li t5, 7
    addi sp, sp, 4
    lw t3, 0(sp)
    slt t3, t5, t3
    xori t3, t3, 1
    sw t3, 0(sp)
    addi sp, sp, 4
    bnez t3, kpl_L_23
    j kpl_L_17
kpl_L_23:
    li a0, 10
    li a7, 11
    ecall
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_24
    j kpl_stack_overflow
kpl_L_24:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_25
    j kpl_stack_overflow
kpl_L_25:
    lw t3, -20(s0)
    sw t3, 0(sp)
    addi sp, sp, 20
    sw s0, -8(sp)
    sw s0, -16(sp)
    mv s0, sp
    jal kpl_L_1
    lw a0, 0(sp)
    addi sp, sp, 4
    li a7, 1
    ecall
    lw t3, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_26
    j kpl_stack_overflow
kpl_L_26:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_27
    j kpl_stack_overflow
kpl_L_27:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t3, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_28
    j kpl_stack_overflow
kpl_L_28:
    li t3, 1
    addi sp, sp, 4
    add t5, t5, t3
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t4, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    lw t5, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_29
    j kpl_stack_overflow
kpl_L_29:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
    j kpl_L_16
kpl_L_17:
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
