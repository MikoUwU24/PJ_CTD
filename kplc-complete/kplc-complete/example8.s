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
    j kpl_L_1
kpl_L_1: # INT
    li t0, 4044
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_1
    j kpl_stack_overflow
kpl_stack_ok_1:
kpl_L_2: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_2
    j kpl_stack_overflow
kpl_stack_ok_2:
    sw t0, -4(s1)
kpl_L_3: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_3
    j kpl_stack_overflow
kpl_stack_ok_3:
    sw a0, -4(s1)
kpl_L_4: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_5: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_5
    j kpl_stack_overflow
kpl_stack_ok_5:
    sw t0, -4(s1)
kpl_L_6: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_6
    j kpl_stack_overflow
kpl_stack_ok_6:
    sw a0, -4(s1)
kpl_L_7: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_8: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_8
    j kpl_stack_overflow
kpl_stack_ok_8:
    sw t0, -4(s1)
kpl_L_9: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_9
    j kpl_stack_overflow
kpl_stack_ok_9:
    sw a0, -4(s1)
kpl_L_10: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_11: # LA
    mv t0, s0
    li t1, 1007
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_11
    j kpl_stack_overflow
kpl_stack_ok_11:
    sw t0, -4(s1)
kpl_L_12: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_12
    j kpl_stack_overflow
kpl_stack_ok_12:
    sw t0, -4(s1)
kpl_L_13: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_13
    j kpl_stack_overflow
kpl_stack_ok_13:
    sw t0, -4(s1)
kpl_L_14: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_15: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_15
    j kpl_stack_overflow
kpl_stack_ok_15:
    sw t0, -4(s1)
kpl_L_16: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_17: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_17
    j kpl_stack_overflow
kpl_stack_ok_17:
    sw t0, -4(s1)
kpl_L_18: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_18
    j kpl_stack_overflow
kpl_stack_ok_18:
    sw t0, -4(s1)
kpl_L_19: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_20: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_21: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_21
    j kpl_L_88
kpl_branch_skip_21:
kpl_L_22: # LA
    mv t0, s0
    li t1, 1008
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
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
kpl_L_24: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_24
    j kpl_stack_overflow
kpl_stack_ok_24:
    sw t0, -4(s1)
kpl_L_25: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_26: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_26
    j kpl_stack_overflow
kpl_stack_ok_26:
    sw t0, -4(s1)
kpl_L_27: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_28: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_28
    j kpl_stack_overflow
kpl_stack_ok_28:
    sw t0, -4(s1)
kpl_L_29: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_29
    j kpl_stack_overflow
kpl_stack_ok_29:
    sw t0, -4(s1)
kpl_L_30: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_31: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_32: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_32
    j kpl_L_78
kpl_branch_skip_32:
kpl_L_33: # LA
    mv t0, s0
    li t1, 1009
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_33
    j kpl_stack_overflow
kpl_stack_ok_33:
    sw t0, -4(s1)
kpl_L_34: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_34
    j kpl_stack_overflow
kpl_stack_ok_34:
    sw t0, -4(s1)
kpl_L_35: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_35
    j kpl_stack_overflow
kpl_stack_ok_35:
    sw t0, -4(s1)
kpl_L_36: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_37: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_37
    j kpl_stack_overflow
kpl_stack_ok_37:
    sw t0, -4(s1)
kpl_L_38: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_39: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_39
    j kpl_stack_overflow
kpl_stack_ok_39:
    sw t0, -4(s1)
kpl_L_40: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_40
    j kpl_stack_overflow
kpl_stack_ok_40:
    sw t0, -4(s1)
kpl_L_41: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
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
    j kpl_L_68
kpl_branch_skip_43:
kpl_L_44: # LA
    mv t0, s0
    li t1, 7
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
    li t1, 1007
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_45
    j kpl_stack_overflow
kpl_stack_ok_45:
    sw t0, -4(s1)
kpl_L_46: # LC
    li t0, 100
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
kpl_L_49: # LV
    mv t0, s0
    li t1, 1008
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_49
    j kpl_stack_overflow
kpl_stack_ok_49:
    sw t0, -4(s1)
kpl_L_50: # LC
    li t0, 10
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_50
    j kpl_stack_overflow
kpl_stack_ok_50:
    sw t0, -4(s1)
kpl_L_51: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_52: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_53: # LV
    mv t0, s0
    li t1, 1009
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_53
    j kpl_stack_overflow
kpl_stack_ok_53:
    sw t0, -4(s1)
kpl_L_54: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_54
    j kpl_stack_overflow
kpl_stack_ok_54:
    sw t0, -4(s1)
kpl_L_55: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_56: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_57: # RI
    jal kpl_read_integer
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_57
    j kpl_stack_overflow
kpl_stack_ok_57:
    sw a0, -4(s1)
kpl_L_58: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_59: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_59
    j kpl_stack_overflow
kpl_stack_ok_59:
    sw t0, -4(s1)
kpl_L_60: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_60
    j kpl_stack_overflow
kpl_stack_ok_60:
    sw t0, -4(s1)
kpl_L_61: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_62: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_62
    j kpl_stack_overflow
kpl_stack_ok_62:
    sw t0, -4(s1)
kpl_L_63: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_64: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_65: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_65
    j kpl_stack_overflow
kpl_stack_ok_65:
    sw t0, -4(s1)
kpl_L_66: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_67: # J
    j kpl_L_39
kpl_L_68: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_69: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_69
    j kpl_stack_overflow
kpl_stack_ok_69:
    sw t0, -4(s1)
kpl_L_70: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_70
    j kpl_stack_overflow
kpl_stack_ok_70:
    sw t0, -4(s1)
kpl_L_71: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_72: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_72
    j kpl_stack_overflow
kpl_stack_ok_72:
    sw t0, -4(s1)
kpl_L_73: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_74: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_75: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_75
    j kpl_stack_overflow
kpl_stack_ok_75:
    sw t0, -4(s1)
kpl_L_76: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_77: # J
    j kpl_L_28
kpl_L_78: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_79: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_79
    j kpl_stack_overflow
kpl_stack_ok_79:
    sw t0, -4(s1)
kpl_L_80: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_80
    j kpl_stack_overflow
kpl_stack_ok_80:
    sw t0, -4(s1)
kpl_L_81: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_82: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_82
    j kpl_stack_overflow
kpl_stack_ok_82:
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
kpl_L_85: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_85
    j kpl_stack_overflow
kpl_stack_ok_85:
    sw t0, -4(s1)
kpl_L_86: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_87: # J
    j kpl_L_17
kpl_L_88: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_89: # LA
    mv t0, s0
    li t1, 1010
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_89
    j kpl_stack_overflow
kpl_stack_ok_89:
    sw t0, -4(s1)
kpl_L_90: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_90
    j kpl_stack_overflow
kpl_stack_ok_90:
    sw t0, -4(s1)
kpl_L_91: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_92: # LA
    mv t0, s0
    li t1, 1007
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_92
    j kpl_stack_overflow
kpl_stack_ok_92:
    sw t0, -4(s1)
kpl_L_93: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_93
    j kpl_stack_overflow
kpl_stack_ok_93:
    sw t0, -4(s1)
kpl_L_94: # LC
    li t0, 0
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
kpl_L_96: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_96
    j kpl_stack_overflow
kpl_stack_ok_96:
    sw t0, -4(s1)
kpl_L_97: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_98: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_98
    j kpl_stack_overflow
kpl_stack_ok_98:
    sw t0, -4(s1)
kpl_L_99: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_99
    j kpl_stack_overflow
kpl_stack_ok_99:
    sw t0, -4(s1)
kpl_L_100: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_101: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_102: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_102
    j kpl_L_172
kpl_branch_skip_102:
kpl_L_103: # LA
    mv t0, s0
    li t1, 1008
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_103
    j kpl_stack_overflow
kpl_stack_ok_103:
    sw t0, -4(s1)
kpl_L_104: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_104
    j kpl_stack_overflow
kpl_stack_ok_104:
    sw t0, -4(s1)
kpl_L_105: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_105
    j kpl_stack_overflow
kpl_stack_ok_105:
    sw t0, -4(s1)
kpl_L_106: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_107: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_107
    j kpl_stack_overflow
kpl_stack_ok_107:
    sw t0, -4(s1)
kpl_L_108: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_109: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_109
    j kpl_stack_overflow
kpl_stack_ok_109:
    sw t0, -4(s1)
kpl_L_110: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_110
    j kpl_stack_overflow
kpl_stack_ok_110:
    sw t0, -4(s1)
kpl_L_111: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_112: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_113: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_113
    j kpl_L_162
kpl_branch_skip_113:
kpl_L_114: # LA
    mv t0, s0
    li t1, 1009
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_114
    j kpl_stack_overflow
kpl_stack_ok_114:
    sw t0, -4(s1)
kpl_L_115: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_115
    j kpl_stack_overflow
kpl_stack_ok_115:
    sw t0, -4(s1)
kpl_L_116: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_116
    j kpl_stack_overflow
kpl_stack_ok_116:
    sw t0, -4(s1)
kpl_L_117: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_118: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_118
    j kpl_stack_overflow
kpl_stack_ok_118:
    sw t0, -4(s1)
kpl_L_119: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_120: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_120
    j kpl_stack_overflow
kpl_stack_ok_120:
    sw t0, -4(s1)
kpl_L_121: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_121
    j kpl_stack_overflow
kpl_stack_ok_121:
    sw t0, -4(s1)
kpl_L_122: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_123: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_124: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_124
    j kpl_L_152
kpl_branch_skip_124:
kpl_L_125: # LA
    mv t0, s0
    li t1, 1010
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_125
    j kpl_stack_overflow
kpl_stack_ok_125:
    sw t0, -4(s1)
kpl_L_126: # LV
    mv t0, s0
    li t1, 1010
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_126
    j kpl_stack_overflow
kpl_stack_ok_126:
    sw t0, -4(s1)
kpl_L_127: # LA
    mv t0, s0
    li t1, 7
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_127
    j kpl_stack_overflow
kpl_stack_ok_127:
    sw t0, -4(s1)
kpl_L_128: # LV
    mv t0, s0
    li t1, 1007
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_128
    j kpl_stack_overflow
kpl_stack_ok_128:
    sw t0, -4(s1)
kpl_L_129: # LC
    li t0, 100
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_129
    j kpl_stack_overflow
kpl_stack_ok_129:
    sw t0, -4(s1)
kpl_L_130: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_131: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_132: # LV
    mv t0, s0
    li t1, 1008
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_132
    j kpl_stack_overflow
kpl_stack_ok_132:
    sw t0, -4(s1)
kpl_L_133: # LC
    li t0, 10
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_133
    j kpl_stack_overflow
kpl_stack_ok_133:
    sw t0, -4(s1)
kpl_L_134: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_135: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_136: # LV
    mv t0, s0
    li t1, 1009
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_136
    j kpl_stack_overflow
kpl_stack_ok_136:
    sw t0, -4(s1)
kpl_L_137: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_137
    j kpl_stack_overflow
kpl_stack_ok_137:
    sw t0, -4(s1)
kpl_L_138: # ML
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    mul t0, t0, t1
    sw t0, -4(s1)
kpl_L_139: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_140: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_141: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_142: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_143: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_143
    j kpl_stack_overflow
kpl_stack_ok_143:
    sw t0, -4(s1)
kpl_L_144: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_144
    j kpl_stack_overflow
kpl_stack_ok_144:
    sw t0, -4(s1)
kpl_L_145: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_146: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_146
    j kpl_stack_overflow
kpl_stack_ok_146:
    sw t0, -4(s1)
kpl_L_147: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_148: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_149: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_149
    j kpl_stack_overflow
kpl_stack_ok_149:
    sw t0, -4(s1)
kpl_L_150: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_151: # J
    j kpl_L_120
kpl_L_152: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_153: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_153
    j kpl_stack_overflow
kpl_stack_ok_153:
    sw t0, -4(s1)
kpl_L_154: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_154
    j kpl_stack_overflow
kpl_stack_ok_154:
    sw t0, -4(s1)
kpl_L_155: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_156: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_156
    j kpl_stack_overflow
kpl_stack_ok_156:
    sw t0, -4(s1)
kpl_L_157: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_158: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_159: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_159
    j kpl_stack_overflow
kpl_stack_ok_159:
    sw t0, -4(s1)
kpl_L_160: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_161: # J
    j kpl_L_109
kpl_L_162: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_163: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_163
    j kpl_stack_overflow
kpl_stack_ok_163:
    sw t0, -4(s1)
kpl_L_164: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_164
    j kpl_stack_overflow
kpl_stack_ok_164:
    sw t0, -4(s1)
kpl_L_165: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_166: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_166
    j kpl_stack_overflow
kpl_stack_ok_166:
    sw t0, -4(s1)
kpl_L_167: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_168: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_169: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_169
    j kpl_stack_overflow
kpl_stack_ok_169:
    sw t0, -4(s1)
kpl_L_170: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_171: # J
    j kpl_L_98
kpl_L_172: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_173: # LV
    mv t0, s0
    li t1, 1010
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_173
    j kpl_stack_overflow
kpl_stack_ok_173:
    sw t0, -4(s1)
kpl_L_174: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
kpl_L_175: # HL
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
