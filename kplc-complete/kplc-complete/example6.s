# KPL to RV32IM for RARS. s0: frame, s1: next stack word,
# s2: stack base, s3: stack limit. KPL addresses are word indices.
.data
.align 2
kpl_stack: .space 8192
kpl_stack_limit: .space 16
kpl_stack_message: .asciz "Runtime error: Stack overflow!\n"
kpl_divide_message: .asciz "Runtime error: Divide by zero!\n"

.text
.globl main
main:
    la s2, kpl_stack
    la s3, kpl_stack_limit
    mv s0, s2
    mv s1, s2
kpl_L_0: # J
    j kpl_L_20
kpl_L_1: # J
    sw ra, 8(s0)
    j kpl_L_2
kpl_L_2: # INT
    li t0, 24
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_2
    j kpl_stack_overflow
kpl_stack_ok_2:
kpl_L_3: # LA
    mv t0, s0
    li t1, 0
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
    sw t0, -4(s1)
kpl_L_4: # LC
    li t0, 10
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
    sw t0, -4(s1)
kpl_L_5: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_6: # EF
    lw ra, 8(s0)
    addi s1, s0, 4
    lw s0, 4(s0)
    ret
kpl_L_7: # J
    sw ra, 8(s0)
    j kpl_L_8
kpl_L_8: # INT
    li t0, 64
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_8
    j kpl_stack_overflow
kpl_stack_ok_8:
kpl_L_9: # LA
    mv t0, s0
    li t1, 15
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_9
    j kpl_stack_overflow
kpl_stack_ok_9:
    sw t0, -4(s1)
kpl_L_10: # LC
    li t0, 97
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_10
    j kpl_stack_overflow
kpl_stack_ok_10:
    sw t0, -4(s1)
kpl_L_11: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_12: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_12
    j kpl_stack_overflow
kpl_stack_ok_12:
    sw t0, -4(s1)
kpl_L_13: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_13
    j kpl_stack_overflow
kpl_stack_ok_13:
kpl_L_14: # LC
    li t0, 10
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_14
    j kpl_stack_overflow
kpl_stack_ok_14:
    sw t0, -4(s1)
kpl_L_15: # LA
    mv t0, s0
    li t1, 15
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_15
    j kpl_stack_overflow
kpl_stack_ok_15:
    sw t0, -4(s1)
kpl_L_16: # DCT
    li t0, 24
    sub s1, s1, t0
kpl_L_17: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_18: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_19: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_20: # INT
    li t0, 420
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_20
    j kpl_stack_overflow
kpl_stack_ok_20:
kpl_L_21: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_21
    j kpl_stack_overflow
kpl_stack_ok_21:
kpl_L_22: # LC
    li t0, 10
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_22
    j kpl_stack_overflow
kpl_stack_ok_22:
    sw t0, -4(s1)
kpl_L_23: # DCT
    li t0, 20
    sub s1, s1, t0
kpl_L_24: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_7
kpl_L_25: # HL
    li a0, 0
    li a7, 93
    ecall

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
