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
    addi sp, sp, -28
    bgeu sp, s3, kpl_L_2
    j kpl_stack_overflow
kpl_L_2:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_3
    j kpl_stack_overflow
kpl_L_3:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 6
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    lw t4, -20(s0)
    slli ra, t4, 2
    sub ra, s2, ra
    lw t4, -4(ra)
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t3, 2
    sub ra, s2, ra
    sw t4, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_5
    j kpl_stack_overflow
kpl_L_5:
    lw t4, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_6
    j kpl_stack_overflow
kpl_L_6:
    lw t5, -24(s0)
    slli ra, t5, 2
    sub ra, s2, ra
    lw t5, -4(ra)
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t4, 2
    sub ra, s2, ra
    sw t5, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_7
    j kpl_stack_overflow
kpl_L_7:
    lw t5, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_8
    j kpl_stack_overflow
kpl_L_8:
    lw a3, -28(s0)
    addi sp, sp, 4
    addi sp, sp, 4
    slli ra, t5, 2
    sub ra, s2, ra
    sw a3, -4(ra)
    lw ra, -12(s0)
    mv sp, s0
    lw s0, -8(s0)
    ret
kpl_L_0:
    addi sp, sp, -24
    bgeu sp, s3, kpl_L_9
    j kpl_stack_overflow
kpl_L_9:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 4
    sw t3, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    mv t3, a0
    addi sp, sp, 4
    lw ra, 0(sp)
    addi sp, sp, 4
    slli ra, ra, 2
    sub ra, s2, ra
    sw t3, -4(ra)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 5
    sw t4, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    mv t3, a0
    addi sp, sp, 4
    lw ra, 0(sp)
    addi sp, sp, 4
    slli ra, ra, 2
    sub ra, s2, ra
    sw t3, -4(ra)
    addi sp, sp, -16
    bgeu sp, s3, kpl_L_14
    j kpl_stack_overflow
kpl_L_14:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_15
    j kpl_stack_overflow
kpl_L_15:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_16
    j kpl_stack_overflow
kpl_L_16:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 5
    sw t3, 4(sp)
    sw t4, 0(sp)
    addi sp, sp, 24
    sw s0, -8(sp)
    sw s0, -16(sp)
    mv s0, sp
    jal kpl_L_1
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_17
    j kpl_stack_overflow
kpl_L_17:
    lw t3, -20(s0)
    addi sp, sp, 4
    mv a0, t3
    li a7, 1
    ecall
    li a0, 10
    li a7, 11
    ecall
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_18
    j kpl_stack_overflow
kpl_L_18:
    lw t4, -24(s0)
    addi sp, sp, 4
    mv a0, t4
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
