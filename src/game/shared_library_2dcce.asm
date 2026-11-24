bits 32

; Shared runtime/library entry at retail campaign 0x2dcce; retain register, stack, callback, and shared-exit contracts.
shared_library_2dcce:
.branch_0:
    push ebx
    push edx
    mov edx, STATE_1C84
    jmp short .branch_4a
.branch_9:
    test byte [edx + 0xc], 3
    jne short .branch_47
    mov eax, 8
    call FUNCTION_23658
    test eax, eax
    jne short .branch_2c
    call FUNCTION_26546
    mov dword [eax], 5
    xor edx, edx
    jmp short .branch_43
.branch_2c:
    mov dword [eax + 4], edx
    mov ebx, dword [STATE_F3520]
    mov dword [eax], ebx
    mov dword [STATE_F3520], eax
    mov dword [edx + 0xc], 3
.branch_43:
    mov eax, edx
    jmp short .branch_89
.branch_47:
    add edx, 0x1a
.branch_4a:
    cmp edx, strict dword STATE_1E8C
    jb short .branch_9
    mov eax, 0x22
    call FUNCTION_23658
    test eax, eax
    je short .branch_7c
    lea edx, [eax + 8]
    mov dword [edx + 0xc], 0x4003
    mov dword [eax + 4], edx
    mov ebx, dword [STATE_F3520]
    mov dword [eax], ebx
    mov dword [STATE_F3520], eax
    jmp short .branch_43
.branch_7c:
    call FUNCTION_26546
    mov dword [eax], 5
    xor eax, eax
.branch_89:
    pop edx
    pop ebx
    ret
