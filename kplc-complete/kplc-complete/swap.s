# KPL to RV32IM for RARS. s0: frame, s1: next stack word,
# s2: stack base, s3: stack limit. KPL addresses are word indices.
.data
.align 2
kpl_stack: .space 8192
kpl_stack_limit: .space 16
kpl_stack_message: .asciz "Runtime error: Stack overflow!\n"
kpl_divide_message: .asciz "Runtime error: Divide by zero!\n"
kpl_io_message: .asciz "Runtime error: IO error!\n"
.align 2
kpl_input_state: .word 0, 0
kpl_input_buffer: .space 128

.text
.globl main
main:
    la s2, kpl_stack
    la s3, kpl_stack_limit
    mv s0, s2
    mv s1, s2
    andi sp, sp, -16
kpl_L_0: # J
    j kpl_L_15
kpl_L_1: # J
    sw ra, 8(s0)
    j kpl_L_2
kpl_L_2: # INT
    li t0, 28
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_2
    j kpl_stack_overflow
kpl_stack_ok_2:
kpl_L_3: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
    sw t0, -4(s1)
kpl_L_4: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
    sw t0, -4(s1)
kpl_L_5: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_6: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_7: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_7
    j kpl_stack_overflow
kpl_stack_ok_7:
    sw t0, -4(s1)
kpl_L_8: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_8
    j kpl_stack_overflow
kpl_stack_ok_8:
    sw t0, -4(s1)
kpl_L_9: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_10: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_11: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_11
    j kpl_stack_overflow
kpl_stack_ok_11:
    sw t0, -4(s1)
kpl_L_12: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_12
    j kpl_stack_overflow
kpl_stack_ok_12:
    sw t0, -4(s1)
kpl_L_13: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_14: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_15: # INT
    li t0, 24
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_15
    j kpl_stack_overflow
kpl_stack_ok_15:
kpl_L_16: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_16
    j kpl_stack_overflow
kpl_stack_ok_16:
    sw t0, -4(s1)
kpl_L_17: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_17
    j kpl_stack_overflow
kpl_stack_ok_17:
    sw a0, -4(s1)
kpl_L_18: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_19: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_19
    j kpl_stack_overflow
kpl_stack_ok_19:
    sw t0, -4(s1)
kpl_L_20: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_20
    j kpl_stack_overflow
kpl_stack_ok_20:
    sw a0, -4(s1)
kpl_L_21: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_22: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_22
    j kpl_stack_overflow
kpl_stack_ok_22:
kpl_L_23: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_23
    j kpl_stack_overflow
kpl_stack_ok_23:
    sw t0, -4(s1)
kpl_L_24: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_24
    j kpl_stack_overflow
kpl_stack_ok_24:
    sw t0, -4(s1)
kpl_L_25: # DCT
    li t0, 24
    sub s1, s1, t0
kpl_L_26: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_27: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_27
    j kpl_stack_overflow
kpl_stack_ok_27:
    sw t0, -4(s1)
kpl_L_28: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_29: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_30: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_30
    j kpl_stack_overflow
kpl_stack_ok_30:
    sw t0, -4(s1)
kpl_L_31: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_32: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_33: # HL
    li a0, 0
    li a7, 93
    ecall

# Get the next byte from stdin, refilling the buffer when empty.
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
    ret
kpl_input_end:
    li a0, -1
    ret

# READI: skip whitespace, read sign and digits, put back the delimiter.
kpl_read_integer:
    addi sp, sp, -16
    sw ra, 12(sp)
    li t3, 0
    li t4, 1
kpl_integer_space:
    jal kpl_read_byte
    bltz a0, kpl_io_error
    li t5, 32
    beq a0, t5, kpl_integer_space
    addi t5, a0, -9
    li t6, 4
    bleu t5, t6, kpl_integer_space
    li t5, 43
    beq a0, t5, kpl_integer_read_start
    li t5, 45
    bne a0, t5, kpl_integer_first_digit
    li t4, -1
kpl_integer_read_start:
    jal kpl_read_byte
kpl_integer_first_digit:
    addi t5, a0, -48
    li t6, 9
    bgtu t5, t6, kpl_io_error
kpl_integer_digits:
    li t6, 10
    mul t3, t3, t6
    add t3, t3, t5
    jal kpl_read_byte
    addi t5, a0, -48
    li t6, 9
    bleu t5, t6, kpl_integer_digits
    bltz a0, kpl_integer_done
    la t0, kpl_input_state
    lw t1, 0(t0)
    addi t1, t1, -1
    sw t1, 0(t0)
kpl_integer_done:
    mul a0, t3, t4
    lw ra, 12(sp)
    addi sp, sp, 16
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
