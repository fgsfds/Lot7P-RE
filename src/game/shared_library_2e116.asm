bits 32

; Shared runtime/library entry at retail campaign 0x2e116; retain register, stack, callback, and shared-exit contracts.
shared_library_2e116:
.branch_0:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    push edx
    push ebx
    mov ebx, 0x10
    mov edi, dword [ebp - 4]
    call FUNCTION_2519D
    push es
    mov eax, ds
    mov es, eax
    sub ecx, ecx
    dec ecx
    xor eax, eax
    repne scasb
    not ecx
    dec ecx
    pop es
    mov edi, dword [ebp - 4]
    mov ebx, dword [ebp - 4]
    mov edx, dword [ebp - 4]
    mov eax, dword [ebp - 8]
    mov esi, ecx
    dec eax
    add edx, ecx
    add ebx, eax
    jmp short .branch_42
.branch_3a:
    dec edx
    dec esi
    mov cl, byte [edx]
    dec eax
    mov byte [ebx], cl
    dec ebx
.branch_42:
    cmp edx, edi
    jne short .branch_3a
    mov edx, dword [ebp - 4]
    add edx, eax
.branch_4b:
    test eax, eax
    jl short .branch_56
    dec eax
    mov byte [edx], 0x30
    dec edx
    jmp short .branch_4b
.branch_56:
    mov eax, dword [ebp - 4]
    add eax, dword [ebp - 8]
    mov byte [eax], 0
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
