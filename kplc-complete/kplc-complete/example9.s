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
    j kpl_L_90
kpl_L_1: # J
    sw ra, 8(s0)
    j kpl_L_83
kpl_L_2: # J
    sw ra, 8(s0)
    j kpl_L_3
kpl_L_3: # INT
    li t0, 28
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
kpl_L_4: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
    sw t0, -4(s1)
kpl_L_5: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_5
    j kpl_stack_overflow
kpl_stack_ok_5:
    sw t0, -4(s1)
kpl_L_6: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_7: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_7
    j kpl_stack_overflow
kpl_stack_ok_7:
    sw t0, -4(s1)
kpl_L_8: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_8
    j kpl_stack_overflow
kpl_stack_ok_8:
    sw t0, -4(s1)
kpl_L_9: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_9
    j kpl_stack_overflow
kpl_stack_ok_9:
    sw t0, -4(s1)
kpl_L_10: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_11: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_11
    j kpl_stack_overflow
kpl_stack_ok_11:
    sw t0, -4(s1)
kpl_L_12: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_13: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_13
    j kpl_stack_overflow
kpl_stack_ok_13:
    sw t0, -4(s1)
kpl_L_14: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_15: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_15
    j kpl_L_30
kpl_branch_skip_15:
kpl_L_16: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_16
    j kpl_stack_overflow
kpl_stack_ok_16:
    sw t0, -4(s1)
kpl_L_17: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_17
    j kpl_stack_overflow
kpl_stack_ok_17:
    sw t0, -4(s1)
kpl_L_18: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_18
    j kpl_stack_overflow
kpl_stack_ok_18:
    sw t0, -4(s1)
kpl_L_19: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_20: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_21: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_21
    j kpl_stack_overflow
kpl_stack_ok_21:
    sw t0, -4(s1)
kpl_L_22: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_22
    j kpl_stack_overflow
kpl_stack_ok_22:
    sw t0, -4(s1)
kpl_L_23: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_24: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_24
    j kpl_stack_overflow
kpl_stack_ok_24:
    sw t0, -4(s1)
kpl_L_25: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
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
kpl_L_29: # J
    j kpl_L_13
kpl_L_30: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_31: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_31
    j kpl_stack_overflow
kpl_stack_ok_31:
    sw t0, -4(s1)
kpl_L_32: # LV
    mv t0, s0
    li t1, 2
kpl_static_step_32:
    lw t0, 12(t0)
    addi t1, t1, -1
    bnez t1, kpl_static_step_32
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_32
    j kpl_stack_overflow
kpl_stack_ok_32:
    sw t0, -4(s1)
kpl_L_33: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_34: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_35: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_36: # LA
    lw t0, 12(s0)
    li t1, 0
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_36
    j kpl_stack_overflow
kpl_stack_ok_36:
    sw t0, -4(s1)
kpl_L_37: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_37
    j kpl_stack_overflow
kpl_stack_ok_37:
    sw t0, -4(s1)
kpl_L_38: # LV
    mv t0, s0
    li t1, 2
kpl_static_step_38:
    lw t0, 12(t0)
    addi t1, t1, -1
    bnez t1, kpl_static_step_38
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_38
    j kpl_stack_overflow
kpl_stack_ok_38:
    sw t0, -4(s1)
kpl_L_39: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_40: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_41: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_42: # J
    sw ra, 8(s0)
    j kpl_L_43
kpl_L_43: # INT
    li t0, 28
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_43
    j kpl_stack_overflow
kpl_stack_ok_43:
kpl_L_44: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_44
    j kpl_stack_overflow
kpl_stack_ok_44:
kpl_L_45: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_45
    j kpl_stack_overflow
kpl_stack_ok_45:
    sw t0, -4(s1)
kpl_L_46: # DCT
    li t0, 20
    sub s1, s1, t0
kpl_L_47: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_2
kpl_L_48: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_48
    j kpl_stack_overflow
kpl_stack_ok_48:
    sw t0, -4(s1)
kpl_L_49: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_49
    j kpl_stack_overflow
kpl_stack_ok_49:
    sw t0, -4(s1)
kpl_L_50: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_51: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_51
    j kpl_stack_overflow
kpl_stack_ok_51:
    sw t0, -4(s1)
kpl_L_52: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_52
    j kpl_stack_overflow
kpl_stack_ok_52:
    sw t0, -4(s1)
kpl_L_53: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_53
    j kpl_stack_overflow
kpl_stack_ok_53:
    sw t0, -4(s1)
kpl_L_54: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_55: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_55
    j kpl_stack_overflow
kpl_stack_ok_55:
    sw t0, -4(s1)
kpl_L_56: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_57: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_57
    j kpl_stack_overflow
kpl_stack_ok_57:
    sw t0, -4(s1)
kpl_L_58: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_59: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_59
    j kpl_L_75
kpl_branch_skip_59:
kpl_L_60: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_60
    j kpl_stack_overflow
kpl_stack_ok_60:
    sw t0, -4(s1)
kpl_L_61: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_61
    j kpl_stack_overflow
kpl_stack_ok_61:
    sw t0, -4(s1)
kpl_L_62: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_63: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_63
    j kpl_stack_overflow
kpl_stack_ok_63:
    sw t0, -4(s1)
kpl_L_64: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_65: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_66: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_66
    j kpl_stack_overflow
kpl_stack_ok_66:
    sw t0, -4(s1)
kpl_L_67: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_67
    j kpl_stack_overflow
kpl_stack_ok_67:
    sw t0, -4(s1)
kpl_L_68: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_69: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_69
    j kpl_stack_overflow
kpl_stack_ok_69:
    sw t0, -4(s1)
kpl_L_70: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_71: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_72: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_72
    j kpl_stack_overflow
kpl_stack_ok_72:
    sw t0, -4(s1)
kpl_L_73: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_74: # J
    j kpl_L_57
kpl_L_75: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_76: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_76
    j kpl_stack_overflow
kpl_stack_ok_76:
    sw t0, -4(s1)
kpl_L_77: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_77
    j kpl_stack_overflow
kpl_stack_ok_77:
    sw t0, -4(s1)
kpl_L_78: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_79: # LV
    mv t0, s0
    li t1, 2
kpl_static_step_79:
    lw t0, 12(t0)
    addi t1, t1, -1
    bnez t1, kpl_static_step_79
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_79
    j kpl_stack_overflow
kpl_stack_ok_79:
    sw t0, -4(s1)
kpl_L_80: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_81: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_82: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_83: # INT
    li t0, 24
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_83
    j kpl_stack_overflow
kpl_stack_ok_83:
kpl_L_84: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_84
    j kpl_stack_overflow
kpl_stack_ok_84:
kpl_L_85: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_85
    j kpl_stack_overflow
kpl_stack_ok_85:
    sw t0, -4(s1)
kpl_L_86: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_86
    j kpl_stack_overflow
kpl_stack_ok_86:
    sw t0, -4(s1)
kpl_L_87: # DCT
    li t0, 24
    sub s1, s1, t0
kpl_L_88: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_42
kpl_L_89: # EF
    lw ra, 8(s0)
    addi s1, s0, 4
    lw s0, 4(s0)
    ret
kpl_L_90: # INT
    li t0, 28
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_90
    j kpl_stack_overflow
kpl_stack_ok_90:
kpl_L_91: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_91
    j kpl_stack_overflow
kpl_stack_ok_91:
    sw t0, -4(s1)
kpl_L_92: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_92
    j kpl_stack_overflow
kpl_stack_ok_92:
    sw a0, -4(s1)
kpl_L_93: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_94: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_94
    j kpl_stack_overflow
kpl_stack_ok_94:
    sw t0, -4(s1)
kpl_L_95: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_95
    j kpl_stack_overflow
kpl_stack_ok_95:
    sw a0, -4(s1)
kpl_L_96: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_97: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_97
    j kpl_stack_overflow
kpl_stack_ok_97:
kpl_L_98: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_98
    j kpl_stack_overflow
kpl_stack_ok_98:
    sw t0, -4(s1)
kpl_L_99: # DCT
    li t0, 20
    sub s1, s1, t0
kpl_L_100: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_101: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_102: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_103: # HL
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
