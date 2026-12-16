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
kpl_output_byte: .byte 0

.text
.globl main
main:
    la s2, kpl_stack
    la s3, kpl_stack_limit
    mv s0, s2
    mv s1, s2
kpl_L_0: # J
    j kpl_L_46
kpl_L_1: # J
    sw ra, 8(s0)
    j kpl_L_2
kpl_L_2: # INT
    li t0, 28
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
kpl_L_5: # NE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    xor t0, t0, t1
    snez t0, t0
    sw t0, -4(s1)
kpl_L_6: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_6
    j kpl_L_45
kpl_branch_skip_6:
kpl_L_7: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_7
    j kpl_stack_overflow
kpl_stack_ok_7:
kpl_L_8: # LV
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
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
kpl_L_10: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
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
kpl_L_12: # LC
    li t0, 6
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_12
    j kpl_stack_overflow
kpl_stack_ok_12:
    sw t0, -4(s1)
kpl_L_13: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_13
    j kpl_stack_overflow
kpl_stack_ok_13:
    sw t0, -4(s1)
kpl_L_14: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_15: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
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
    li t0, 28
    sub s1, s1, t0
kpl_L_18: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_19: # LA
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_19
    j kpl_stack_overflow
kpl_stack_ok_19:
    sw t0, -4(s1)
kpl_L_20: # LV
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_20
    j kpl_stack_overflow
kpl_stack_ok_20:
    sw t0, -4(s1)
kpl_L_21: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_21
    j kpl_stack_overflow
kpl_stack_ok_21:
    sw t0, -4(s1)
kpl_L_22: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_23: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_24: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_25: # LV
    lw t0, 12(s0)
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_25
    j kpl_stack_overflow
kpl_stack_ok_25:
    sw t0, -4(s1)
kpl_L_26: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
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
kpl_L_29: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_29
    j kpl_stack_overflow
kpl_stack_ok_29:
    sw t0, -4(s1)
kpl_L_30: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
    ecall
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
kpl_L_32: # WRI
    lw a0, -4(s1)
    addi s1, s1, -4
    li a7, 1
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
kpl_L_35: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_35
    j kpl_stack_overflow
kpl_stack_ok_35:
    sw t0, -4(s1)
kpl_L_36: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_37: # LC
    li t0, 6
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_37
    j kpl_stack_overflow
kpl_stack_ok_37:
    sw t0, -4(s1)
kpl_L_38: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_38
    j kpl_stack_overflow
kpl_stack_ok_38:
    sw t0, -4(s1)
kpl_L_39: # SB
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    sub t0, t0, t1
    sw t0, -4(s1)
kpl_L_40: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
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
kpl_L_42: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_42
    j kpl_stack_overflow
kpl_stack_ok_42:
    sw t0, -4(s1)
kpl_L_43: # DCT
    li t0, 28
    sub s1, s1, t0
kpl_L_44: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_45: # EP
    lw ra, 8(s0)
    mv s1, s0
    lw s0, 4(s0)
    ret
kpl_L_46: # INT
    li t0, 36
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_46
    j kpl_stack_overflow
kpl_stack_ok_46:
kpl_L_47: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_47
    j kpl_stack_overflow
kpl_stack_ok_47:
    sw t0, -4(s1)
kpl_L_48: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_48
    j kpl_stack_overflow
kpl_stack_ok_48:
    sw t0, -4(s1)
kpl_L_49: # LC
    li t0, 1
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
kpl_L_51: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_51
    j kpl_stack_overflow
kpl_stack_ok_51:
    sw t0, -4(s1)
kpl_L_52: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_53: # LC
    li t0, 4
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_53
    j kpl_stack_overflow
kpl_stack_ok_53:
    sw t0, -4(s1)
kpl_L_54: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_55: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_55
    j kpl_L_91
kpl_branch_skip_55:
kpl_L_56: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_56
    j kpl_stack_overflow
kpl_stack_ok_56:
    sw t0, -4(s1)
kpl_L_57: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_57
    j kpl_stack_overflow
kpl_stack_ok_57:
    sw t0, -4(s1)
kpl_L_58: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_58
    j kpl_stack_overflow
kpl_stack_ok_58:
    sw t0, -4(s1)
kpl_L_59: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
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
    li t0, 4
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_62
    j kpl_stack_overflow
kpl_stack_ok_62:
    sw t0, -4(s1)
kpl_L_63: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_64: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_64
    j kpl_L_76
kpl_branch_skip_64:
kpl_L_65: # LC
    li t0, 32
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_65
    j kpl_stack_overflow
kpl_stack_ok_65:
    sw t0, -4(s1)
kpl_L_66: # WRC
    lw t0, -4(s1)
    addi s1, s1, -4
    la a1, kpl_output_byte
    sb t0, 0(a1)
    li a0, 1
    li a2, 1
    li a7, 64
    ecall
kpl_L_67: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_67
    j kpl_stack_overflow
kpl_stack_ok_67:
    sw t0, -4(s1)
kpl_L_68: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_68
    j kpl_stack_overflow
kpl_stack_ok_68:
    sw t0, -4(s1)
kpl_L_69: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_70: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_70
    j kpl_stack_overflow
kpl_stack_ok_70:
    sw t0, -4(s1)
kpl_L_71: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_72: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_73: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_73
    j kpl_stack_overflow
kpl_stack_ok_73:
    sw t0, -4(s1)
kpl_L_74: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_75: # J
    j kpl_L_62
kpl_L_76: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_77: # LA
    mv t0, s0
    li t1, 8
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_77
    j kpl_stack_overflow
kpl_stack_ok_77:
    sw t0, -4(s1)
kpl_L_78: # RC
    jal kpl_read_byte
    bgez a0, kpl_char_ok_78
    j kpl_io_error
kpl_char_ok_78:
    slli a0, a0, 24
    srai a0, a0, 24
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_78
    j kpl_stack_overflow
kpl_stack_ok_78:
    sw a0, -4(s1)
kpl_L_79: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_80: # LV
    mv t0, s0
    li t1, 8
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_80
    j kpl_stack_overflow
kpl_stack_ok_80:
    sw t0, -4(s1)
kpl_L_81: # WRC
    lw t0, -4(s1)
    addi s1, s1, -4
    la a1, kpl_output_byte
    sb t0, 0(a1)
    li a0, 1
    li a2, 1
    li a7, 64
    ecall
kpl_L_82: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_82
    j kpl_stack_overflow
kpl_stack_ok_82:
    sw t0, -4(s1)
kpl_L_83: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_83
    j kpl_stack_overflow
kpl_stack_ok_83:
    sw t0, -4(s1)
kpl_L_84: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_85: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_85
    j kpl_stack_overflow
kpl_stack_ok_85:
    sw t0, -4(s1)
kpl_L_86: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_87: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_88: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_88
    j kpl_stack_overflow
kpl_stack_ok_88:
    sw t0, -4(s1)
kpl_L_89: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_90: # J
    j kpl_L_53
kpl_L_91: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_92: # LA
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_92
    j kpl_stack_overflow
kpl_stack_ok_92:
    sw t0, -4(s1)
kpl_L_93: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_93
    j kpl_stack_overflow
kpl_stack_ok_93:
    sw t0, -4(s1)
kpl_L_94: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_95: # LA
    mv t0, s0
    li t1, 7
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_95
    j kpl_stack_overflow
kpl_stack_ok_95:
    sw t0, -4(s1)
kpl_L_96: # LC
    li t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_96
    j kpl_stack_overflow
kpl_stack_ok_96:
    sw t0, -4(s1)
kpl_L_97: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_98: # LA
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_98
    j kpl_stack_overflow
kpl_stack_ok_98:
    sw t0, -4(s1)
kpl_L_99: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_99
    j kpl_stack_overflow
kpl_stack_ok_99:
    sw t0, -4(s1)
kpl_L_100: # LC
    li t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_100
    j kpl_stack_overflow
kpl_stack_ok_100:
    sw t0, -4(s1)
kpl_L_101: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_102: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_102
    j kpl_stack_overflow
kpl_stack_ok_102:
    sw t0, -4(s1)
kpl_L_103: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_104: # LC
    li t0, 4
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_104
    j kpl_stack_overflow
kpl_stack_ok_104:
    sw t0, -4(s1)
kpl_L_105: # LE
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    slt t0, t1, t0
    xori t0, t0, 1
    sw t0, -4(s1)
kpl_L_106: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_106
    j kpl_L_126
kpl_branch_skip_106:
kpl_L_107: # LA
    mv t0, s0
    li t1, 4
    slli t1, t1, 2
    add t0, t0, t1
    sub t0, t0, s2
    srli t0, t0, 2
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_107
    j kpl_stack_overflow
kpl_stack_ok_107:
    sw t0, -4(s1)
kpl_L_108: # LC
    li t0, 0
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_108
    j kpl_stack_overflow
kpl_stack_ok_108:
    sw t0, -4(s1)
kpl_L_109: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_110: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_110
    j kpl_stack_overflow
kpl_stack_ok_110:
kpl_L_111: # LV
    mv t0, s0
    li t1, 5
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_111
    j kpl_stack_overflow
kpl_stack_ok_111:
    sw t0, -4(s1)
kpl_L_112: # LV
    mv t0, s0
    li t1, 6
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_112
    j kpl_stack_overflow
kpl_stack_ok_112:
    sw t0, -4(s1)
kpl_L_113: # LV
    mv t0, s0
    li t1, 7
    slli t1, t1, 2
    add t0, t0, t1
    lw t0, 0(t0)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_113
    j kpl_stack_overflow
kpl_stack_ok_113:
    sw t0, -4(s1)
kpl_L_114: # DCT
    li t0, 28
    sub s1, s1, t0
kpl_L_115: # CALL
    mv t0, s0
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
kpl_L_116: # WLN
    li a0, 10
    li a7, 11
    ecall
kpl_L_117: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_117
    j kpl_stack_overflow
kpl_stack_ok_117:
    sw t0, -4(s1)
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
kpl_L_120: # LC
    li t0, 1
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_120
    j kpl_stack_overflow
kpl_stack_ok_120:
    sw t0, -4(s1)
kpl_L_121: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_122: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
kpl_L_123: # CV
    lw t0, -4(s1)
    addi s1, s1, 4
    bgeu s3, s1, kpl_stack_ok_123
    j kpl_stack_overflow
kpl_stack_ok_123:
    sw t0, -4(s1)
kpl_L_124: # LI
    lw t0, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    lw t0, 0(t0)
    sw t0, -4(s1)
kpl_L_125: # J
    j kpl_L_104
kpl_L_126: # DCT
    li t0, 4
    sub s1, s1, t0
kpl_L_127: # HL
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
