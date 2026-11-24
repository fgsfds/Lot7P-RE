bits 32

; Shared runtime/library entry at retail campaign 0x2df93; retain register, stack, callback, and shared-exit contracts.
shared_library_2df93:
.branch_0:
    push ecx
    push esi
    mov esi, edx
    xor ecx, ecx
    mov byte [ebx + 0x17], cl
    mov edx, ebx
    mov byte [ebx + 0x16], 0x20
    call FUNCTION_2E08D
    mov dword [ebx + 4], ecx
    mov edx, eax
    cmp byte [eax], 0x30
    jb short .branch_40
    cmp byte [eax], 0x39
    ja short .branch_40
.branch_23:
    imul ecx, dword [ebx + 4], 0xa
    xor edx, edx
    mov dl, byte [eax]
    sub edx, 0x30
    add ecx, edx
    inc eax
    mov dword [ebx + 4], ecx
    cmp byte [eax], 0x30
    jb short .branch_5c
    cmp byte [eax], 0x39
    jbe short .branch_23
    jmp short .branch_5c
.branch_40:
    cmp byte [eax], 0x2a
    jne short .branch_5c
    add dword [esi], 4
    mov edx, dword [esi]
    mov edx, dword [edx - 4]
    mov dword [ebx + 4], edx
    test edx, edx
    jge short .branch_5b
    neg dword [ebx + 4]
    or byte [ebx + 0x14], 8
.branch_5b:
    inc eax
.branch_5c:
    mov dword [ebx + 8], 0xffffffff
    cmp byte [eax], 0x2e
    jne short .branch_ab
    inc eax
    mov dword [ebx + 8], 0
    cmp byte [eax], 0x2a
    jne short .branch_8e
    add dword [esi], 4
    mov edx, dword [esi]
    mov edx, dword [edx - 4]
    mov dword [ebx + 8], edx
    test edx, edx
    jge short .branch_8b
    mov dword [ebx + 8], 0xffffffff
.branch_8b:
    inc eax
    jmp short .branch_ab
.branch_8e:
    cmp byte [eax], 0x30
    jb short .branch_ab
    cmp byte [eax], 0x39
    ja short .branch_ab
    imul ecx, dword [ebx + 8], 0xa
    xor edx, edx
    mov dl, byte [eax]
    sub edx, 0x30
    add ecx, edx
    inc eax
    mov dword [ebx + 8], ecx
    jmp short .branch_8e
.branch_ab:
    mov cl, byte [eax]
    lea edx, [eax + 1]
    cmp cl, 0x4e
    jb short .branch_cc
    jbe short .branch_f1
    cmp cl, 0x6c
    jb short .branch_c5
    jbe short .branch_da
    cmp cl, 0x77
    je short .branch_da
    jmp short .branch_f7
.branch_c5:
    cmp cl, 0x68
    je short .branch_e1
    jmp short .branch_f7
.branch_cc:
    cmp cl, 0x46
    jb short .branch_f7
    jbe short .branch_e9
    cmp cl, 0x4c
    je short .branch_f1
    jmp short .branch_f7
.branch_da:
    inc eax
    or byte [ebx + 0x14], 0x20
    jmp short .branch_f7
.branch_e1:
    mov eax, edx
    or byte [ebx + 0x14], 0x10
    jmp short .branch_f7
.branch_e9:
    mov eax, edx
    or byte [ebx + 0x14], 0x80
    jmp short .branch_f7
.branch_f1:
    mov eax, edx
    or byte [ebx + 0x14], 0x40
.branch_f7:
    pop esi
    pop ecx
    ret
