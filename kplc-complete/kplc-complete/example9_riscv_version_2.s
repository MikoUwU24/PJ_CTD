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
    j kpl_L_2
kpl_L_3:
    sw ra, -12(s0)
    addi sp, sp, -28
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_5
    j kpl_stack_overflow
kpl_L_5:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 6
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_6
    j kpl_stack_overflow
kpl_L_6:
    li t4, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_9
    j kpl_stack_overflow
kpl_L_9:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    li t3, 1
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t5, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t4, 4(sp)
    sw t5, 0(sp)
kpl_L_7:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    lw t4, -20(s0)
    addi sp, sp, 4
    lw t5, 0(sp)
    slt t5, t4, t5
    xori t5, t5, 1
    sw t5, 0(sp)
    addi sp, sp, 4
    bnez t5, kpl_L_14
    j kpl_L_8
kpl_L_14:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_15
    j kpl_stack_overflow
kpl_L_15:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 6
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_16
    j kpl_stack_overflow
kpl_L_16:
    lw t3, -28(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_17
    j kpl_stack_overflow
kpl_L_17:
    lw t4, -24(s0)
    addi sp, sp, 4
    add t3, t3, t4
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t5, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    lw t3, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_18
    j kpl_stack_overflow
kpl_L_18:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_19
    j kpl_stack_overflow
kpl_L_19:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t3, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_20
    j kpl_stack_overflow
kpl_L_20:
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
    bgeu sp, s3, kpl_L_21
    j kpl_stack_overflow
kpl_L_21:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
    j kpl_L_7
kpl_L_8:
    addi sp, sp, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_22
    j kpl_stack_overflow
kpl_L_22:
    lw t5, -28(s0)
    mv t0, s0
    li t1, 2
kpl_L_23:
    lw t0, -16(t0)
    addi t1, t1, -1
    bnez t1, kpl_L_23
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_24
    j kpl_stack_overflow
kpl_L_24:
    lw t3, -28(t0)
    addi sp, sp, 4
    add t5, t5, t3
    addi sp, sp, 4
    mv a0, t5
    li a7, 1
    ecall
    li a0, 10
    li a7, 11
    ecall
    lw t0, -16(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_25
    j kpl_stack_overflow
kpl_L_25:
    sub t3, s2, t0
    srli t3, t3, 2
    addi t3, t3, 0
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_26
    j kpl_stack_overflow
kpl_L_26:
    lw t4, -28(s0)
    mv t0, s0
    li t1, 2
kpl_L_27:
    lw t0, -16(t0)
    addi t1, t1, -1
    bnez t1, kpl_L_27
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_28
    j kpl_stack_overflow
kpl_L_28:
    lw t5, -28(t0)
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    lw ra, -12(s0)
    mv sp, s0
    lw s0, -8(s0)
    ret
kpl_L_29:
    sw ra, -12(s0)
    addi sp, sp, -28
    bgeu sp, s3, kpl_L_30
    j kpl_stack_overflow
kpl_L_30:
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_31
    j kpl_stack_overflow
kpl_L_31:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_32
    j kpl_stack_overflow
kpl_L_32:
    lw t4, -20(s0)
    sw t4, 0(sp)
    addi sp, sp, 20
    lw t0, -16(s0)
    sw s0, -8(sp)
    sw t0, -16(sp)
    mv s0, sp
    jal kpl_L_3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_33
    j kpl_stack_overflow
kpl_L_33:
    lw t4, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_34
    j kpl_stack_overflow
kpl_L_34:
    li t5, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t4, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_37
    j kpl_stack_overflow
kpl_L_37:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 6
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_38
    j kpl_stack_overflow
kpl_L_38:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_39
    j kpl_stack_overflow
kpl_L_39:
    li t4, 1
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_40
    j kpl_stack_overflow
kpl_L_40:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
kpl_L_35:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_41
    j kpl_stack_overflow
kpl_L_41:
    lw t5, -20(s0)
    addi sp, sp, 4
    lw t3, 0(sp)
    slt t3, t5, t3
    xori t3, t3, 1
    sw t3, 0(sp)
    addi sp, sp, 4
    bnez t3, kpl_L_42
    j kpl_L_36
kpl_L_42:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_43
    j kpl_stack_overflow
kpl_L_43:
    lw t3, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_44
    j kpl_stack_overflow
kpl_L_44:
    lw t4, -24(s0)
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_45
    j kpl_stack_overflow
kpl_L_45:
    lw t5, -28(s0)
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_46
    j kpl_stack_overflow
kpl_L_46:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_47
    j kpl_stack_overflow
kpl_L_47:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t4, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_48
    j kpl_stack_overflow
kpl_L_48:
    li t4, 1
    addi sp, sp, 4
    add t3, t3, t4
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t5, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    lw t3, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_49
    j kpl_stack_overflow
kpl_L_49:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t3, 4(sp)
    sw t4, 0(sp)
    j kpl_L_35
kpl_L_36:
    addi sp, sp, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_50
    j kpl_stack_overflow
kpl_L_50:
    lw t3, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_51
    j kpl_stack_overflow
kpl_L_51:
    lw t4, -24(s0)
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    mv t0, s0
    li t1, 2
kpl_L_52:
    lw t0, -16(t0)
    addi t1, t1, -1
    bnez t1, kpl_L_52
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_53
    j kpl_stack_overflow
kpl_L_53:
    lw t5, -28(t0)
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    lw ra, -12(s0)
    mv sp, s0
    lw s0, -8(s0)
    ret
kpl_L_2:
    addi sp, sp, -24
    bgeu sp, s3, kpl_L_54
    j kpl_stack_overflow
kpl_L_54:
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_55
    j kpl_stack_overflow
kpl_L_55:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_56
    j kpl_stack_overflow
kpl_L_56:
    lw t4, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_57
    j kpl_stack_overflow
kpl_L_57:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 5
    sw t4, 4(sp)
    sw t5, 0(sp)
    addi sp, sp, 24
    sw s0, -8(sp)
    sw s0, -16(sp)
    mv s0, sp
    jal kpl_L_29
    lw ra, -12(s0)
    addi sp, s0, -4
    lw s0, -8(s0)
    ret
kpl_L_0:
    addi sp, sp, -28
    bgeu sp, s3, kpl_L_58
    j kpl_stack_overflow
kpl_L_58:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_59
    j kpl_stack_overflow
kpl_L_59:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 6
    sw t4, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_60
    j kpl_stack_overflow
kpl_L_60:
    mv t4, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_61
    j kpl_stack_overflow
kpl_L_61:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 4
    sw t5, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_62
    j kpl_stack_overflow
kpl_L_62:
    mv t5, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_63
    j kpl_stack_overflow
kpl_L_63:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_64
    j kpl_stack_overflow
kpl_L_64:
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
    li a0, 10
    li a7, 11
    ecall
    li a0, 0
    li a7, 93
    ecall

.data
kpl_stack_message: .asciz "Runtime error: Stack overflow!\n"
kpl_divide_message: .asciz "Runtime error: Divide by zero!\n"
kpl_io_message: .asciz "Runtime error: IO error!\n"
.align 2
kpl_input_state: .word 0, 0
kpl_input_buffer: .space 128

.text

kpl_read_byte:
    la t0, kpl_input_state
    lw t1, 0(t0)
    lw t2, 4(t0)
    bltu t1, t2, kpl_input_ready
    li a0, 0
    la a1, kpl_input_buffer
    li a2, 128
    li a7, 63
    ecall
    blez a0, kpl_input_end
    li t1, 0
    sw a0, 4(t0)
kpl_input_ready:
    la t2, kpl_input_buffer
    add t2, t2, t1
    lbu a0, 0(t2)
    addi t1, t1, 1
    sw t1, 0(t0)
    jr t6
kpl_input_end:
    li a0, -1
    jr t6

kpl_read_integer:
    li t3, 0
    li t4, 1
kpl_integer_space:
    jal t6, kpl_read_byte
    bltz a0, kpl_io_error
    li t5, 32
    beq a0, t5, kpl_integer_space
    addi t5, a0, -9
    li t2, 4
    bleu t5, t2, kpl_integer_space
    li t5, 43
    beq a0, t5, kpl_integer_read_start
    li t5, 45
    bne a0, t5, kpl_integer_first_digit
    li t4, -1
kpl_integer_read_start:
    jal t6, kpl_read_byte
kpl_integer_first_digit:
    addi t5, a0, -48
    li t2, 9
    bgtu t5, t2, kpl_io_error
kpl_integer_digits:
    li t2, 10
    mul t3, t3, t2
    add t3, t3, t5
    jal t6, kpl_read_byte
    addi t5, a0, -48
    li t2, 9
    bleu t5, t2, kpl_integer_digits
    bltz a0, kpl_integer_done
    la t0, kpl_input_state
    lw t1, 0(t0)
    addi t1, t1, -1
    sw t1, 0(t0)
kpl_integer_done:
    mul a0, t3, t4
    ret

kpl_io_error:
    la a0, kpl_io_message
    j kpl_runtime_error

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
