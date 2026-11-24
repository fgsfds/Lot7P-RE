bits 32

; Dispatch floating power errors and restore the x87 result and original stack contract.
power_error_dispatch:
    push eax
    push ebx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 8
    mov al, byte [ebp + 0x24]
    cmp al, 1
    ja short .branch_3f
    test al, al
    jne short .branch_38
    fldz
    fcomp qword [ebp + 0x1c]
    fnstsw ax
    sahf
    jae short .branch_28
.branch_1e:
    xor eax, eax
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], eax
    jmp short .branch_6d
.branch_28:
    jbe short .branch_31
    mov eax, 0x8047
    jmp short .branch_5f
.branch_31:
    mov eax, 0x4047
    jmp short .branch_5f
.branch_38:
    mov eax, 0x2047
    jmp short .branch_5f
.branch_3f:
    fldz
    fcomp qword [ebp + 0x1c]
    fnstsw ax
    sahf
    jae short .branch_1e
    fldz
    fcomp qword [ebp + 0x14]
    fnstsw ax
    sahf
    jae short .branch_5a
    mov eax, 0x8107
    jmp short .branch_5f
.branch_5a:
    mov eax, 0x1107
.branch_5f:
    lea edx, [ebp + 0x14]
    lea ebx, [ebp + 0x1c]
    call FUNCTION_3AD2B
    fstp qword [ebp - 8]
.branch_6d:
    fld qword [ebp - 8]
    leave
    pop edx
    pop ebx
    pop eax
    ret 0x14
