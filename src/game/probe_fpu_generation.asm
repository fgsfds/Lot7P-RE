bits 32

; Probe x87 infinity comparison behavior, restoring the requested control word and stack.
probe_fpu_generation:
.branch_0:
    push ax
    wait
    fninit
    fld1
    fldz
    fdivp st1
    fld st0
    fchs
    fcompp
    wait
    fnstsw ax
    mov al, 2
    sahf
    je near .branch_1f
    mov al, 3
.branch_1f:
    wait
    fninit
    wait
    fldcw word [esp]
    xchg word [esp], ax
    pop ax
    ret
