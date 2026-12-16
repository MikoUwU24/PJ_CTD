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
    j kpl_L_92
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
    lw t0, 12(s0)
    li t1, 14
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
    sw t0, -4(s1)
kpl_L_4: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
    sw a0, -4(s1)
kpl_L_5: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_6: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_6
    j kpl_stack_overflow
kpl_stack_ok_6:
    sw t0, -4(s1)
kpl_L_7: # CV
    lw t0, -4(s1)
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
kpl_L_10: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_10
    j kpl_stack_overflow
kpl_stack_ok_10:
    sw t0, -4(s1)
kpl_L_11: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_12: # LV
    lw t0, 12(s0)
    li t1, 14
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_12
    j kpl_stack_overflow
kpl_stack_ok_12:
    sw t0, -4(s1)
kpl_L_13: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_14: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_14
    j kpl_L_31
kpl_branch_skip_14:
kpl_L_15: # LA
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_15
    j kpl_stack_overflow
kpl_stack_ok_15:
    sw t0, -4(s1)
kpl_L_16: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_16
    j kpl_stack_overflow
kpl_stack_ok_16:
    sw t0, -4(s1)
kpl_L_17: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_17
    j kpl_stack_overflow
kpl_stack_ok_17:
    sw t0, -4(s1)
kpl_L_18: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_19: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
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
kpl_L_22: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_22
    j kpl_stack_overflow
kpl_stack_ok_22:
    sw t0, -4(s1)
kpl_L_23: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_23
    j kpl_stack_overflow
kpl_stack_ok_23:
    sw t0, -4(s1)
kpl_L_24: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_25: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_25
    j kpl_stack_overflow
kpl_stack_ok_25:
    sw t0, -4(s1)
kpl_L_26: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_27: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_28: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_28
    j kpl_stack_overflow
kpl_stack_ok_28:
    sw t0, -4(s1)
kpl_L_29: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_30: # J
    j kpl_L_12
kpl_L_31: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_32: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_33: # J
    sw ra, 8(s0)
    j kpl_L_34
kpl_L_34: # INT
    li t0, 20
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_34
    j kpl_stack_overflow
kpl_stack_ok_34:
kpl_L_35: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_35
    j kpl_stack_overflow
kpl_stack_ok_35:
    sw t0, -4(s1)
kpl_L_36: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_36
    j kpl_stack_overflow
kpl_stack_ok_36:
    sw t0, -4(s1)
kpl_L_37: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_37
    j kpl_stack_overflow
kpl_stack_ok_37:
    sw t0, -4(s1)
kpl_L_38: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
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
kpl_L_41: # LV
    lw t0, 12(s0)
    li t1, 14
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_41
    j kpl_stack_overflow
kpl_stack_ok_41:
    sw t0, -4(s1)
kpl_L_42: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_43: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_43
    j kpl_L_61
kpl_branch_skip_43:
kpl_L_44: # LA
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_44
    j kpl_stack_overflow
kpl_stack_ok_44:
    sw t0, -4(s1)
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
kpl_L_46: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_46
    j kpl_stack_overflow
kpl_stack_ok_46:
    sw t0, -4(s1)
kpl_L_47: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_48: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_49: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_50: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_51: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_52: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_52
    j kpl_stack_overflow
kpl_stack_ok_52:
    sw t0, -4(s1)
kpl_L_53: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_53
    j kpl_stack_overflow
kpl_stack_ok_53:
    sw t0, -4(s1)
kpl_L_54: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_55: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_55
    j kpl_stack_overflow
kpl_stack_ok_55:
    sw t0, -4(s1)
kpl_L_56: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_57: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_58: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_58
    j kpl_stack_overflow
kpl_stack_ok_58:
    sw t0, -4(s1)
kpl_L_59: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_60: # J
    j kpl_L_41
kpl_L_61: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_62: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_63: # J
    sw ra, 8(s0)
    j kpl_L_64
kpl_L_64: # INT
    li t0, 24
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_64
    j kpl_stack_overflow
kpl_stack_ok_64:
kpl_L_65: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_65
    j kpl_stack_overflow
kpl_stack_ok_65:
    sw t0, -4(s1)
kpl_L_66: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_66
    j kpl_stack_overflow
kpl_stack_ok_66:
    sw t0, -4(s1)
kpl_L_67: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_68: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_68
    j kpl_stack_overflow
kpl_stack_ok_68:
    sw t0, -4(s1)
kpl_L_69: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_69
    j kpl_stack_overflow
kpl_stack_ok_69:
    sw t0, -4(s1)
kpl_L_70: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_71: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_71
    j kpl_stack_overflow
kpl_stack_ok_71:
    sw t0, -4(s1)
kpl_L_72: # LV
    lw t0, 12(s0)
    li t1, 14
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_72
    j kpl_stack_overflow
kpl_stack_ok_72:
    sw t0, -4(s1)
kpl_L_73: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_74: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_74
    j kpl_L_91
kpl_branch_skip_74:
kpl_L_75: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_75
    j kpl_stack_overflow
kpl_stack_ok_75:
    sw t0, -4(s1)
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
kpl_L_77: # LA
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_77
    j kpl_stack_overflow
kpl_stack_ok_77:
    sw t0, -4(s1)
kpl_L_78: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_78
    j kpl_stack_overflow
kpl_stack_ok_78:
    sw t0, -4(s1)
kpl_L_79: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_79
    j kpl_stack_overflow
kpl_stack_ok_79:
    sw t0, -4(s1)
kpl_L_80: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_81: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_82: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_83: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_84: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_85: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_85
    j kpl_stack_overflow
kpl_stack_ok_85:
    sw t0, -4(s1)
kpl_L_86: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_86
    j kpl_stack_overflow
kpl_stack_ok_86:
    sw t0, -4(s1)
kpl_L_87: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_87
    j kpl_stack_overflow
kpl_stack_ok_87:
    sw t0, -4(s1)
kpl_L_88: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_89: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_90: # J
    j kpl_L_71
kpl_L_91: # EF
    lw ra, 8(s0)
    addi s1, s0, 4
    lw s0, 4(s0)
    ret
kpl_L_92: # INT
    li t0, 64
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_92
    j kpl_stack_overflow
kpl_stack_ok_92:
kpl_L_93: # LA
    mv t0, s0
    li t1, 15
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_93
    j kpl_stack_overflow
kpl_stack_ok_93:
    sw t0, -4(s1)
kpl_L_94: # LC
    li t0, 121
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_94
    j kpl_stack_overflow
kpl_stack_ok_94:
    sw t0, -4(s1)
kpl_L_95: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_96: # LV
    mv t0, s0
    li t1, 15
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_96
    j kpl_stack_overflow
kpl_stack_ok_96:
    sw t0, -4(s1)
kpl_L_97: # LC
    li t0, 121
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_97
    j kpl_stack_overflow
kpl_stack_ok_97:
    sw t0, -4(s1)
kpl_L_98: # EQ
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    xor t0, t0, t1
    seqz t0, t0
    sw t0, -4(s1)
kpl_L_99: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_99
    j kpl_L_114
kpl_branch_skip_99:
kpl_L_100: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_100
    j kpl_stack_overflow
kpl_stack_ok_100:
kpl_L_101: # DCT
    li t0, 16
    sub s1, s1, t0
kpl_L_102: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_103: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_103
    j kpl_stack_overflow
kpl_stack_ok_103:
kpl_L_104: # DCT
    li t0, 16
    sub s1, s1, t0
kpl_L_105: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_33
kpl_L_106: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_106
    j kpl_stack_overflow
kpl_stack_ok_106:
kpl_L_107: # DCT
    li t0, 16
    sub s1, s1, t0
kpl_L_108: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_63
kpl_L_109: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_110: # LA
    mv t0, s0
    li t1, 15
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_110
    j kpl_stack_overflow
kpl_stack_ok_110:
    sw t0, -4(s1)
kpl_L_111: # RC
    jal kpl_read_byte
    bgez a0, kpl_char_ok_111
    j kpl_io_error
kpl_char_ok_111:
    slli a0, a0, 24
    srai a0, a0, 24
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_111
    j kpl_stack_overflow
kpl_stack_ok_111:
    sw a0, -4(s1)
kpl_L_112: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_113: # J
    j kpl_L_96
kpl_L_114: # HL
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
