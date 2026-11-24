bits 32

; Raise ST0 to the unsigned 16-bit exponent in AX by repeated squaring.
floating_integer_power:
.branch_0:
    shr ax, 1
    jbe short .branch_9
    fmul st0
    jmp short .branch_0
.branch_9:
    jae short .branch_1e
    fld st0
.branch_d:
    je short .branch_1a
    fmul st0
    shr ax, 1
    jae short .branch_18
    fmul st1, st0
.branch_18:
    jmp short .branch_d
.branch_1a:
    fstp st0
    jmp short .branch_22
.branch_1e:
    fstp st0
    fld1
.branch_22:
    ret
