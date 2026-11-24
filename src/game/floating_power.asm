bits 32

; Compute floating power with integer-exponent fast paths and runtime error handling.
floating_power:
    push ebp
    db 0x8b, 0xec ; mov ebp, esp (original register encoding)
    ftst
    sub esp, 0x18
    wait
    fnstsw word [ebp - 8]
    fst qword [ebp - 0x18]
    mov ah, byte [ebp - 7]
    sahf
    jne short .branch_2f
    mov al, 0
.branch_17:
    fstp st0
    fstp qword [ebp - 0x10]
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], edx
    call MATH_POWER_ERROR
    sub esp, 8
    jmp near .branch_11a
.branch_2f:
    fld st1
    frndint
    fcomp st2
    wait
    fnstsw word [ebp - 6]
    wait
    mov ah, byte [ebp - 5]
    jae short .branch_7a
    mov al, 1
    sahf
    jne short .branch_17
    mov ax, 2
    mov word [ebp - 4], ax
    fild word [ebp - 4]
    fld st2
    fprem
    wait
    fnstsw word [ebp - 4]
    wait
    mov ah, byte [ebp - 3]
    sahf
    mov ah, 0
    jp short .branch_71
    ftst
    wait
    fnstsw word [ebp - 4]
    wait
    mov ah, byte [ebp - 3]
    sahf
    mov ah, 0
    je short .branch_71
    mov ah, 1
.branch_71:
    mov byte [ebp - 7], ah
    fstp st0
    fstp st0
    jmp short .branch_81
.branch_7a:
    sahf
    jne near .branch_fb
.branch_81:
    fld st1
    fstp qword [ebp - 0x10]
    wait
    mov ax, word [ebp - 0xa]
    and ax, 0x7ff0
    sub ax, 0x3ff0
    cmp ax, strict word 0x100
    jae short .branch_fb
    fld st1
    fistp dword [ebp - 4]
    wait
    mov ax, word [ebp - 2]
    db 0x66, 0xb, 0xc0 ; or ax, ax (original register encoding)
    jne short .branch_b3
    mov ax, word [ebp - 4]
    call FLOATING_INTEGER_POWER
    jmp short .branch_d1
.branch_b3:
    inc ax
    jne near .branch_fb
    or ax, word [ebp - 4]
    je near .branch_fb
    neg ax
    call FLOATING_INTEGER_POWER
    fld1
    fdivrp st1
.branch_d1:
    fst qword [ebp - 8]
    wait
    mov ax, word [ebp - 8]
    or ax, word [ebp - 6]
    or ax, word [ebp - 4]
    jne short .branch_f7
    mov ax, word [ebp - 2]
    shl ax, 1
    cmp ax, strict word 0xffe0
    jne short .branch_f7
.branch_f0:
    mov al, 2
    jmp near .branch_17
.branch_f7:
    fstp st1
    jmp short .branch_11a
.branch_fb:
    fldln2
    fmul st2
    fxch st1
    fabs
    fyl2x
    mov al, 7
    call MATH_EXPONENTIAL_HELPER
    cmp al, 0
    jne short .branch_f0
    mov ah, byte [ebp - 7]
    sahf
    jae short .branch_118
    fchs
.branch_118:
    fstp st1
.branch_11a:
    fstp qword [ebp - 8]
    fld qword [ebp - 8]
    wait
    db 0x8b, 0xe5 ; mov esp, ebp (original register encoding)
    pop ebp
    ret
