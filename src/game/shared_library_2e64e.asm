bits 32

; Shared runtime/library entry at retail campaign 0x2e64e; retain register, stack, callback, and shared-exit contracts.
shared_library_2e64e:
.branch_0:
    push ebx
    push ecx
    mov ebx, eax
    test byte [edx + 0xc], 2
    jne short .branch_23
    call FUNCTION_26546
    mov dword [eax], 4
    mov eax, 0xffffffff
    or byte [edx + 0xc], 0x20
    jmp near .branch_96
.branch_23:
    cmp dword [edx + 8], 0
    jne short .branch_30
    mov eax, edx
    call FUNCTION_26552
.branch_30:
    mov ecx, 0x400
    cmp ebx, 0xa
    jne short .branch_6d
    mov ecx, 0x600
    test byte [edx + 0xc], 0x40
    jne short .branch_6d
    or byte [edx + 0xd], 0x10
    mov eax, dword [edx]
    mov byte [eax], 0xd
    inc dword [edx]
    inc dword [edx + 4]
    mov eax, dword [edx + 4]
    cmp eax, dword [edx + 0x14]
    jne short .branch_6d
    mov eax, edx
    call FUNCTION_2649B
    test eax, eax
    je short .branch_6d
.branch_66:
    mov eax, 0xffffffff
    jmp short .branch_96
.branch_6d:
    or byte [edx + 0xd], 0x10
    mov eax, dword [edx]
    mov byte [eax], bl
    inc dword [edx]
    inc dword [edx + 4]
    test dword [edx + 0xc], ecx
    jne short .branch_87
    mov eax, dword [edx + 4]
    cmp eax, dword [edx + 0x14]
    jne short .branch_92
.branch_87:
    mov eax, edx
    call FUNCTION_2649B
    test eax, eax
    jne short .branch_66
.branch_92:
    xor eax, eax
    mov al, bl
.branch_96:
    pop ecx
    pop ebx
    ret
