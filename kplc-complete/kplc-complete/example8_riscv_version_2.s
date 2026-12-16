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
    li t0, -4044
    add sp, sp, t0
    bgeu sp, s3, kpl_L_0
    j kpl_stack_overflow
kpl_L_0:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_1
    j kpl_stack_overflow
kpl_L_1:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 5
    sw t3, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_2
    j kpl_stack_overflow
kpl_L_2:
    mv t3, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_3
    j kpl_stack_overflow
kpl_L_3:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 4
    sw t4, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_4
    j kpl_stack_overflow
kpl_L_4:
    mv t4, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_5
    j kpl_stack_overflow
kpl_L_5:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 6
    sw t5, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_6
    j kpl_stack_overflow
kpl_L_6:
    mv t5, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_9
    j kpl_stack_overflow
kpl_L_9:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 1007
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_10
    j kpl_stack_overflow
kpl_L_10:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_11
    j kpl_stack_overflow
kpl_L_11:
    li t5, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t4, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_12
    j kpl_stack_overflow
kpl_L_12:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t3, 4(sp)
    sw t4, 0(sp)
kpl_L_7:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_13
    j kpl_stack_overflow
kpl_L_13:
    lw t3, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_14
    j kpl_stack_overflow
kpl_L_14:
    li t4, 1
    addi sp, sp, 4
    sub t3, t3, t4
    addi sp, sp, 4
    lw t4, 0(sp)
    slt t4, t3, t4
    xori t4, t4, 1
    sw t4, 0(sp)
    addi sp, sp, 4
    bnez t4, kpl_L_15
    j kpl_L_8
kpl_L_15:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_18
    j kpl_stack_overflow
kpl_L_18:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 1008
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_19
    j kpl_stack_overflow
kpl_L_19:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_20
    j kpl_stack_overflow
kpl_L_20:
    li t3, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t5, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_21
    j kpl_stack_overflow
kpl_L_21:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t4, 4(sp)
    sw t5, 0(sp)
kpl_L_16:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_22
    j kpl_stack_overflow
kpl_L_22:
    lw t4, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_23
    j kpl_stack_overflow
kpl_L_23:
    li t5, 1
    addi sp, sp, 4
    sub t4, t4, t5
    addi sp, sp, 4
    lw t5, 0(sp)
    slt t5, t4, t5
    xori t5, t5, 1
    sw t5, 0(sp)
    addi sp, sp, 4
    bnez t5, kpl_L_24
    j kpl_L_17
kpl_L_24:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_27
    j kpl_stack_overflow
kpl_L_27:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 1009
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_28
    j kpl_stack_overflow
kpl_L_28:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_29
    j kpl_stack_overflow
kpl_L_29:
    li t4, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_30
    j kpl_stack_overflow
kpl_L_30:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
kpl_L_25:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_31
    j kpl_stack_overflow
kpl_L_31:
    lw t5, -28(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_32
    j kpl_stack_overflow
kpl_L_32:
    li t3, 1
    addi sp, sp, 4
    sub t5, t5, t3
    addi sp, sp, 4
    lw t3, 0(sp)
    slt t3, t5, t3
    xori t3, t3, 1
    sw t3, 0(sp)
    addi sp, sp, 4
    bnez t3, kpl_L_33
    j kpl_L_26
kpl_L_33:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_34
    j kpl_stack_overflow
kpl_L_34:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 7
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_35
    j kpl_stack_overflow
kpl_L_35:
    li t1, 1007
    slli t1, t1, 2
    sub t0, s0, t1
    lw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_36
    j kpl_stack_overflow
kpl_L_36:
    li t5, 100
    addi sp, sp, 4
    mul t4, t4, t5
    addi sp, sp, 4
    add t3, t3, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_37
    j kpl_stack_overflow
kpl_L_37:
    li t1, 1008
    slli t1, t1, 2
    sub t0, s0, t1
    lw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_38
    j kpl_stack_overflow
kpl_L_38:
    li t5, 10
    addi sp, sp, 4
    mul t4, t4, t5
    addi sp, sp, 4
    add t3, t3, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_39
    j kpl_stack_overflow
kpl_L_39:
    li t1, 1009
    slli t1, t1, 2
    sub t0, s0, t1
    lw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_40
    j kpl_stack_overflow
kpl_L_40:
    li t5, 1
    addi sp, sp, 4
    mul t4, t4, t5
    addi sp, sp, 4
    add t3, t3, t4
    sw t3, 0(sp)
    jal kpl_read_integer
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_41
    j kpl_stack_overflow
kpl_L_41:
    mv t3, a0
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_42
    j kpl_stack_overflow
kpl_L_42:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_43
    j kpl_stack_overflow
kpl_L_43:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t4, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_44
    j kpl_stack_overflow
kpl_L_44:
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
    bgeu sp, s3, kpl_L_45
    j kpl_stack_overflow
kpl_L_45:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t3, 4(sp)
    sw t4, 0(sp)
    j kpl_L_25
kpl_L_26:
    addi sp, sp, 4
    lw t3, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_46
    j kpl_stack_overflow
kpl_L_46:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_47
    j kpl_stack_overflow
kpl_L_47:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t3, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_48
    j kpl_stack_overflow
kpl_L_48:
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
    bgeu sp, s3, kpl_L_49
    j kpl_stack_overflow
kpl_L_49:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
    j kpl_L_16
kpl_L_17:
    addi sp, sp, 4
    lw t5, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_50
    j kpl_stack_overflow
kpl_L_50:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_51
    j kpl_stack_overflow
kpl_L_51:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t5, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_52
    j kpl_stack_overflow
kpl_L_52:
    li t5, 1
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_53
    j kpl_stack_overflow
kpl_L_53:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t4, 4(sp)
    sw t5, 0(sp)
    j kpl_L_7
kpl_L_8:
    addi sp, sp, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_54
    j kpl_stack_overflow
kpl_L_54:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 1010
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_55
    j kpl_stack_overflow
kpl_L_55:
    li t5, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t4, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_58
    j kpl_stack_overflow
kpl_L_58:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 1007
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_59
    j kpl_stack_overflow
kpl_L_59:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_60
    j kpl_stack_overflow
kpl_L_60:
    li t4, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_61
    j kpl_stack_overflow
kpl_L_61:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
kpl_L_56:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_62
    j kpl_stack_overflow
kpl_L_62:
    lw t5, -24(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_63
    j kpl_stack_overflow
kpl_L_63:
    li t3, 1
    addi sp, sp, 4
    sub t5, t5, t3
    addi sp, sp, 4
    lw t3, 0(sp)
    slt t3, t5, t3
    xori t3, t3, 1
    sw t3, 0(sp)
    addi sp, sp, 4
    bnez t3, kpl_L_64
    j kpl_L_57
kpl_L_64:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_67
    j kpl_stack_overflow
kpl_L_67:
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 1008
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_68
    j kpl_stack_overflow
kpl_L_68:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_69
    j kpl_stack_overflow
kpl_L_69:
    li t5, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t4, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_70
    j kpl_stack_overflow
kpl_L_70:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t3, 4(sp)
    sw t4, 0(sp)
kpl_L_65:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_71
    j kpl_stack_overflow
kpl_L_71:
    lw t3, -20(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_72
    j kpl_stack_overflow
kpl_L_72:
    li t4, 1
    addi sp, sp, 4
    sub t3, t3, t4
    addi sp, sp, 4
    lw t4, 0(sp)
    slt t4, t3, t4
    xori t4, t4, 1
    sw t4, 0(sp)
    addi sp, sp, 4
    bnez t4, kpl_L_73
    j kpl_L_66
kpl_L_73:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_76
    j kpl_stack_overflow
kpl_L_76:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 1009
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_77
    j kpl_stack_overflow
kpl_L_77:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_78
    j kpl_stack_overflow
kpl_L_78:
    li t3, 0
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t5, 2
    sub t0, s2, t0
    sw t3, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_79
    j kpl_stack_overflow
kpl_L_79:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t4, 4(sp)
    sw t5, 0(sp)
kpl_L_74:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_80
    j kpl_stack_overflow
kpl_L_80:
    lw t4, -28(s0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_81
    j kpl_stack_overflow
kpl_L_81:
    li t5, 1
    addi sp, sp, 4
    sub t4, t4, t5
    addi sp, sp, 4
    lw t5, 0(sp)
    slt t5, t4, t5
    xori t5, t5, 1
    sw t5, 0(sp)
    addi sp, sp, 4
    bnez t5, kpl_L_82
    j kpl_L_75
kpl_L_82:
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_83
    j kpl_stack_overflow
kpl_L_83:
    sub t5, s2, s0
    srli t5, t5, 2
    addi t5, t5, 1010
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_84
    j kpl_stack_overflow
kpl_L_84:
    li t1, 1010
    slli t1, t1, 2
    sub t0, s0, t1
    lw t3, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_85
    j kpl_stack_overflow
kpl_L_85:
    sub t4, s2, s0
    srli t4, t4, 2
    addi t4, t4, 7
    sw t5, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_86
    j kpl_stack_overflow
kpl_L_86:
    li t1, 1007
    slli t1, t1, 2
    sub t0, s0, t1
    lw t5, -4(t0)
    sw t3, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_87
    j kpl_stack_overflow
kpl_L_87:
    li t3, 100
    addi sp, sp, 4
    mul t5, t5, t3
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_88
    j kpl_stack_overflow
kpl_L_88:
    li t1, 1008
    slli t1, t1, 2
    sub t0, s0, t1
    lw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_89
    j kpl_stack_overflow
kpl_L_89:
    li t3, 10
    addi sp, sp, 4
    mul t5, t5, t3
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_90
    j kpl_stack_overflow
kpl_L_90:
    li t1, 1009
    slli t1, t1, 2
    sub t0, s0, t1
    lw t5, -4(t0)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_91
    j kpl_stack_overflow
kpl_L_91:
    li t3, 1
    addi sp, sp, 4
    mul t5, t5, t3
    addi sp, sp, 4
    add t4, t4, t5
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    addi sp, sp, 4
    lw t5, 0(sp)
    add t5, t5, t4
    addi sp, sp, 4
    lw t0, 0(sp)
    addi sp, sp, 4
    slli t0, t0, 2
    sub t0, s2, t0
    sw t5, -4(t0)
    lw t3, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_92
    j kpl_stack_overflow
kpl_L_92:
    mv t4, t3
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_93
    j kpl_stack_overflow
kpl_L_93:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t3, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_94
    j kpl_stack_overflow
kpl_L_94:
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
    bgeu sp, s3, kpl_L_95
    j kpl_stack_overflow
kpl_L_95:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t5, 4(sp)
    sw t3, 0(sp)
    j kpl_L_74
kpl_L_75:
    addi sp, sp, 4
    lw t5, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_96
    j kpl_stack_overflow
kpl_L_96:
    mv t3, t5
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_97
    j kpl_stack_overflow
kpl_L_97:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t5, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_98
    j kpl_stack_overflow
kpl_L_98:
    li t5, 1
    addi sp, sp, 4
    add t4, t4, t5
    addi sp, sp, 4
    addi sp, sp, 4
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_99
    j kpl_stack_overflow
kpl_L_99:
    mv t5, t4
    slli t0, t5, 2
    sub t0, s2, t0
    lw t5, -4(t0)
    sw t4, 4(sp)
    sw t5, 0(sp)
    j kpl_L_65
kpl_L_66:
    addi sp, sp, 4
    lw t4, 0(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_100
    j kpl_stack_overflow
kpl_L_100:
    mv t5, t4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_101
    j kpl_stack_overflow
kpl_L_101:
    mv t3, t5
    slli t0, t3, 2
    sub t0, s2, t0
    lw t3, -4(t0)
    sw t4, 8(sp)
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_102
    j kpl_stack_overflow
kpl_L_102:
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
    bgeu sp, s3, kpl_L_103
    j kpl_stack_overflow
kpl_L_103:
    mv t4, t3
    slli t0, t4, 2
    sub t0, s2, t0
    lw t4, -4(t0)
    sw t3, 4(sp)
    sw t4, 0(sp)
    j kpl_L_56
kpl_L_57:
    addi sp, sp, 4
    addi sp, sp, -4
    bgeu sp, s3, kpl_L_104
    j kpl_stack_overflow
kpl_L_104:
    li t1, 1010
    slli t1, t1, 2
    sub t0, s0, t1
    lw t3, -4(t0)
    addi sp, sp, 4
    mv a0, t3
    li a7, 1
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
