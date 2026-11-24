bits 32

; Compute an x87 exponential with explicit range and control-word handling.
floating_exponential:
    mov al, 4
    push ebp
    db 0x8b, 0xec ; mov ebp, esp (original register encoding)
    sub esp, 0x10
    fcom qword cs:[EXP_UPPER_LIMIT]
    wait
    fnstsw word [ebp - 0x10]
    wait
    mov ah, byte [ebp - 0xf]
    sahf
    jbe short .branch_32
    cmp al, 7
    je short .branch_2c
    fstp qword [ebp - 0x10]
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], edx
    call FUNCTION_3ACA9
.branch_2c:
    mov al, 1
    db 0x8b, 0xe5 ; mov esp, ebp (original register encoding)
    pop ebp
    ret
.branch_32:
    fcom qword cs:[EXP_LOWER_LIMIT]
    wait
    fnstsw word [ebp - 0x10]
    wait
    mov ah, byte [ebp - 0xf]
    sahf
    ja short .branch_48
    fldz
    jmp short .branch_9c
.branch_48:
    cmp byte [FPU_KIND], 3
    jne short .branch_67
    fldl2e
    fmulp st1
    fld st0
    frndint
    fxch st1
    fsub st1
    f2xm1
    fld1
    faddp st1
    fscale
    jmp short .branch_9c
.branch_67:
    fldl2e
    fmulp st1
    fld1
    fchs
    fld st1
    wait
    fnstcw word [ebp - 0x10]
    wait
    mov al, byte [ebp - 0xf]
    and byte [ebp - 0xf], 0xf3
    or byte [ebp - 0xf], 4
    wait
    fldcw word [ebp - 0x10]
    frndint
    mov byte [ebp - 0xf], al
    wait
    fldcw word [ebp - 0x10]
    fxch st2
    fsub st2
    fscale
    f2xm1
    fsubrp st1
    fmul st0
    fscale
.branch_9c:
    fstp st1
    mov al, 0
    db 0x8b, 0xe5 ; mov esp, ebp (original register encoding)
    pop ebp
    ret
