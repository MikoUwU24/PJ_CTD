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
    j kpl_L_4
kpl_L_1: # J
    j kpl_L_2
kpl_L_2: # INT
    li t0, 20
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_2
    j kpl_stack_overflow
kpl_stack_ok_2:
kpl_L_3: # EF
    lw ra, 8(s0)
    addi s1, s0, 4
    lw s0, 4(s0)
    ret
kpl_L_4: # INT
    li t0, 16
    add s1, s1, t0
    bgeu s3, s1, kpl_stack_ok_4
    j kpl_stack_overflow
kpl_stack_ok_4:
kpl_L_5: # HL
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
