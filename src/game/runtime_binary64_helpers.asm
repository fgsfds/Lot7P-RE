bits 32

; Binary64 classification and decimal rounding helpers with shared register/stack entries.
runtime_binary64_helpers:
.branch_0:
    push ebx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 8
    mov edx, dword [ebp + 0x18]
    mov eax, dword [ebp + 0x10]
    mov dword [ebp - 8], eax
    mov eax, dword [ebp + 0x14]
    mov dword [ebp - 4], eax
    mov ax, word [ebp - 2]
    and ax, 0x7ff0
    cmp ax, strict word 0x7ff0
    jne short .branch_6a
    mov eax, edx
    test byte [ebp - 1], 0x80
    je short .branch_33
    lea eax, [edx + 1]
    mov byte [edx], 0x2d
.branch_33:
    movzx ebx, word [ebp - 6]
    movzx edx, word [ebp - 8]
    or edx, ebx
    movzx ebx, word [ebp - 4]
    or edx, ebx
    mov bx, word [ebp - 2]
    and bl, 0xf
    xor bh, bh
    movzx ebx, bx
    or edx, ebx
    jne short .branch_5b
    mov edx, dword [STATE_1498]
    jmp short .branch_61
.branch_5b:
    mov edx, dword [STATE_149C]
.branch_61:
    mov dword [eax], edx
    mov eax, 1
    jmp short .branch_6c
.branch_6a:
    xor eax, eax
.branch_6c:
    leave
    pop edx
    pop ebx
    ret 0xc
    push ebx
    push ecx
    push edx
    push ebp
    mov ebp, esp
    mov ebx, dword [ebp + 0x1c]
    mov ecx, dword [ebp + 0x20]
    cmp eax, ebx
    je short .branch_95
    mov edx, ebx
    sub edx, eax
    push edx
    push dword [ebp + 0x18]
    push dword [ebp + 0x14]
    call .branch_af
    fstp qword [ebp + 0x14]
.branch_95:
    lea eax, [ebp + 0x14]
    mov edx, ecx
    call FUNCTION_3B8DA
    mov eax, ebx
    mov edx, ecx
    call FUNCTION_3B8A0
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret 0x10
.branch_af:
    push eax
    push ebx
    push ecx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 8
    mov ecx, dword [ebp + 0x20]
    fld qword [ebp + 0x18]
    fcomp qword [STATE_15D0]
    fnstsw ax
    sahf
    jne short .branch_d9
    mov eax, dword [STATE_15E0]
    mov dword [ebp + 0x18], eax
    mov eax, dword [STATE_15E4]
    jmp short .branch_f4
.branch_d9:
    fld qword [ebp + 0x18]
    fcomp qword [STATE_15D8]
    fnstsw ax
    sahf
    jne short .branch_f7
    mov eax, dword [STATE_15E8]
    mov dword [ebp + 0x18], eax
    mov eax, dword [STATE_15EC]
.branch_f4:
    mov dword [ebp + 0x1c], eax
.branch_f7:
    mov eax, STATE_15F0
    test ecx, ecx
    jge short .branch_11a
    mov edx, ecx
    neg edx
    cmp edx, strict dword 0x134
    jle short .branch_133
    fld qword [ebp + 0x18]
    fdiv qword [eax + 2]
    sub edx, strict dword 0xd8
    jmp short .branch_130
.branch_11a:
    mov edx, ecx
    cmp ecx, strict dword 0x134
    jle short .branch_133
    fld qword [ebp + 0x18]
    fmul qword [eax + 2]
    lea edx, [ecx - 0xd8]
.branch_130:
    fstp qword [ebp + 0x18]
.branch_133:
    mov dword [ebp - 8], 0
    mov dword [ebp - 4], 0x3ff00000
.branch_141:
    movsx ebx, word [eax]
    cmp edx, ebx
    jl short .branch_153
    fld qword [ebp - 8]
    fmul qword [eax + 2]
    sub edx, ebx
    fstp qword [ebp - 8]
.branch_153:
    test edx, edx
    je short .branch_162
    cmp word [eax], 1
    je short .branch_141
    add eax, 0xa
    jmp short .branch_141
.branch_162:
    test ecx, ecx
    jge short .branch_16e
    fld qword [ebp + 0x18]
    fdiv qword [ebp - 8]
    jmp short .branch_174
.branch_16e:
    fld qword [ebp + 0x18]
    fmul qword [ebp - 8]
.branch_174:
    fstp qword [ebp + 0x18]
    fld qword [ebp + 0x18]
    leave
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret 0xc
