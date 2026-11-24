bits 32

; Shared runtime/library entry at retail campaign 0x2e17c; retain register, stack, callback, and shared-exit contracts.
shared_library_2e17c:
.branch_0:
    push ecx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov ecx, eax
    mov esi, ebx
    mov dword [ebp - 4], edx
    test edx, edx
    jge short .branch_1c
    neg dword [ebp - 4]
    lea ecx, [eax + 1]
    mov byte [eax], 0x2d
.branch_1c:
    cmp dword [esi + 8], -1
    jne short .branch_29
    mov dword [esi + 8], 4
.branch_29:
    mov ebx, 0xa
    xor eax, eax
    mov edx, ecx
    mov ax, word [ebp - 2]
    call FUNCTION_2519D
    mov ebx, ecx
.branch_3d:
    lea edx, [ecx + 1]
    cmp byte [ecx], 0
    je short .branch_49
    mov ecx, edx
    jmp short .branch_3d
.branch_49:
    cmp dword [esi + 8], 0
    je short .branch_77
    mov byte [ecx], 0x2e
    xor eax, eax
    mov ecx, edx
    jmp short .branch_6f
.branch_58:
    mov word [ebp - 2], 0
    imul edx, dword [ebp - 4], 0xa
    mov dword [ebp - 4], edx
    mov dl, byte [ebp - 2]
    add dl, 0x30
    inc eax
    mov byte [ecx], dl
    inc ecx
.branch_6f:
    cmp eax, dword [esi + 8]
    jl short .branch_58
    mov byte [ecx], 0
.branch_77:
    test byte [ebp - 3], 0x80
    je short .branch_c7
.branch_7d:
    cmp ecx, ebx
    jne short .branch_b2
    lea ecx, [ebx + 1]
    mov byte [ebx], 0x31
.branch_87:
    lea eax, [ecx + 1]
    cmp byte [ecx], 0x30
    jne short .branch_93
    mov ecx, eax
    jmp short .branch_87
.branch_93:
    cmp byte [ecx], 0x2e
    jne short .branch_a9
    mov byte [ecx], 0x30
    lea ecx, [eax + 1]
    mov byte [eax], 0x2e
.branch_a1:
    cmp byte [ecx], 0x30
    jne short .branch_a9
    inc ecx
    jmp short .branch_a1
.branch_a9:
    mov byte [ecx], 0x30
    inc ecx
    mov byte [ecx], 0
    jmp short .branch_c7
.branch_b2:
    dec ecx
    cmp byte [ecx], 0x2e
    jne short .branch_b9
    dec ecx
.branch_b9:
    cmp byte [ecx], 0x39
    je short .branch_c2
    inc byte [ecx]
    jmp short .branch_c7
.branch_c2:
    mov byte [ecx], 0x30
    jmp short .branch_7d
.branch_c7:
    mov esp, ebp
    pop ebp
    pop esi
    pop ecx
    ret
