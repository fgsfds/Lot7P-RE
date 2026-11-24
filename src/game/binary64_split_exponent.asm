bits 32

; Split a binary64 argument into the x87 fractional result and integer exponent output.
binary64_split_exponent:
.branch_0:
    push eax
    push edx
    push ebp
    mov ebp, esp
    sub esp, 8
    mov eax, dword [ebp + 0x10]
    mov dword [ebp - 8], eax
    mov eax, dword [ebp + 0x14]
    xor edx, edx
    mov dword [ebp - 4], eax
    fldz
    fcomp qword [ebp + 0x10]
    fnstsw ax
    sahf
    je short .branch_41
    mov dx, word [ebp - 2]
    and dx, 0x7ff0
    movzx edx, dx
    and word [ebp - 2], 0x800f
    sar edx, 4
    or word [ebp - 2], 0x3fe0
    sub edx, strict dword 0x3fe
.branch_41:
    mov eax, dword [ebp + 0x18]
    mov dword [eax], edx
    fld qword [ebp - 8]
    leave
    pop edx
    pop eax
    ret 0xc
