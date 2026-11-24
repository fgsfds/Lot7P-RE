bits 32

; Stack-argument math-error entry preserving the original x87 result and cleanup.
math_error_stack_entry:
.branch_0:
    push eax
    push ebx
    push ecx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 8
    mov cl, byte [ebp + 0x20]
    cmp cl, 1
    jb short .branch_41
    cmp cl, 3
    jbe short .branch_1e
    cmp cl, 4
    je short .branch_2d
    jmp short .branch_41
.branch_1e:
    mov al, cl
    or al, 0x40
    movzx eax, al
    lea edx, [ebp + 0x18]
    or ah, 0x20
    jmp short .branch_65
.branch_2d:
    fldz
    fcomp qword [ebp + 0x18]
    fnstsw ax
    sahf
    jbe short .branch_41
    xor eax, eax
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], eax
    jmp short .branch_6d
.branch_41:
    movzx ebx, cl
    or bh, 1
    mov edx, ebx
    or dh, 0x80
    cmp cl, 6
    jne short .branch_60
    fldz
    fcomp qword [ebp + 0x18]
    fnstsw ax
    sahf
    jbe short .branch_60
    or bh, 0x10
    mov edx, ebx
.branch_60:
    mov eax, edx
    lea edx, [ebp + 0x18]
.branch_65:
    call FUNCTION_3AD21
    fstp qword [ebp - 8]
.branch_6d:
    fld qword [ebp - 8]
    leave
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret 0xc
