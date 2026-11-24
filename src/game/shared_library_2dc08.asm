bits 32

; Shared runtime/library entry at retail campaign 0x2dc08; retain register, stack, callback, and shared-exit contracts.
shared_library_2dc08:
.branch_0:
    push esi
    push edi
    push ebp
    sub esp, 4
    mov ebp, dword [esp + 0x14]
    mov edi, ebx
    lea ebx, [eax + ebp]
    lea esi, [eax + ecx]
    cmp dword [ebx], 0
    jne short .branch_1d
    mov ebx, dword [esi]
    mov dword [edx], ebx
    jmp short .branch_2b
.branch_1d:
    mov edx, dword [ebx]
    add edx, ecx
    mov dword [esp], edx
    mov ebx, dword [esp]
    mov edx, dword [esi]
    mov dword [ebx], edx
.branch_2b:
    lea edx, [eax + ecx]
    mov esi, dword [edx]
    lea ebx, [eax + ebp]
    test esi, esi
    jne short .branch_3d
    mov edx, dword [ebx]
    mov dword [edi], edx
    jmp short .branch_43
.branch_3d:
    add esi, ebp
    mov edx, dword [ebx]
    mov dword [esi], edx
.branch_43:
    mov dword [ecx + eax], 0
    mov dword [eax + ebp], 0
    add esp, 4
    pop ebp
    pop edi
    pop esi
    ret 4
