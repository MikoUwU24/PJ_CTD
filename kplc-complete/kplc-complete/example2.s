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
    j kpl_L_22
kpl_L_1: # J
    sw ra, 8(s0)
    j kpl_L_2
kpl_L_2: # INT
    li t0, 20
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_2
    j kpl_stack_overflow
kpl_stack_ok_2:
kpl_L_3: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
    sw t0, -4(s1)
kpl_L_4: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
    sw t0, -4(s1)
kpl_L_5: # EQ
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    xor t0, t0, t1
    seqz t0, t0
    sw t0, -4(s1)
kpl_L_6: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_6
    j kpl_L_11
kpl_branch_skip_6:
kpl_L_7: # LA
    mv t0, s0
    li t1, 0
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_7
    j kpl_stack_overflow
kpl_stack_ok_7:
    sw t0, -4(s1)
kpl_L_8: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_8
    j kpl_stack_overflow
kpl_stack_ok_8:
    sw t0, -4(s1)
kpl_L_9: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_10: # J
    j kpl_L_21
kpl_L_11: # LA
    mv t0, s0
    li t1, 0
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_11
    j kpl_stack_overflow
kpl_stack_ok_11:
    sw t0, -4(s1)
kpl_L_12: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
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
kpl_L_14: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_14
    j kpl_stack_overflow
kpl_stack_ok_14:
    sw t0, -4(s1)
kpl_L_15: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_15
    j kpl_stack_overflow
kpl_stack_ok_15:
    sw t0, -4(s1)
kpl_L_16: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_17: # DCT
    li t0, 20
    sub s1, s1, t0
kpl_L_18: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_19: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_20: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_21: # EF
    lw ra, 8(s0)
    addi s1, s0, 4
    lw s0, 4(s0)
    ret
kpl_L_22: # INT
    li t0, 20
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
kpl_L_24: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_24
    j kpl_stack_overflow
kpl_stack_ok_24:
    sw t0, -4(s1)
kpl_L_25: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_25
    j kpl_stack_overflow
kpl_stack_ok_25:
    sw t0, -4(s1)
kpl_L_26: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_27: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_27
    j kpl_stack_overflow
kpl_stack_ok_27:
    sw t0, -4(s1)
kpl_L_28: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_29: # LC
    li t0, 7
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_29
    j kpl_stack_overflow
kpl_stack_ok_29:
    sw t0, -4(s1)
kpl_L_30: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_31: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_31
    j kpl_L_47
kpl_branch_skip_31:
kpl_L_32: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_33: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_33
    j kpl_stack_overflow
kpl_stack_ok_33:
kpl_L_34: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_34
    j kpl_stack_overflow
kpl_stack_ok_34:
    sw t0, -4(s1)
kpl_L_35: # DCT
    li t0, 20
    sub s1, s1, t0
kpl_L_36: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_37: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_38: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_38
    j kpl_stack_overflow
kpl_stack_ok_38:
    sw t0, -4(s1)
kpl_L_39: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_39
    j kpl_stack_overflow
kpl_stack_ok_39:
    sw t0, -4(s1)
kpl_L_40: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_41: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_41
    j kpl_stack_overflow
kpl_stack_ok_41:
    sw t0, -4(s1)
kpl_L_42: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_43: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_44: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_44
    j kpl_stack_overflow
kpl_stack_ok_44:
    sw t0, -4(s1)
kpl_L_45: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_46: # J
    j kpl_L_29
kpl_L_47: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_48: # HL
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
