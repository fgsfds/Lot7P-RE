bits 32

; Shared runtime/library entry at retail campaign 0x2e0f5; retain register, stack, callback, and shared-exit contracts.
shared_library_2e0f5:
.branch_0:
    push ecx
    push esi
    push es
    mov ecx, ebx
    mov si, dx
    mov edx, eax
    xor eax, eax
.branch_c:
    mov es, esi
    mov ebx, edx
    add edx, 2
    db 0x66, 0x26, 0x83, 0x3b, 0x0 ; cmp word es:[ebx], 0 (original prefix order)
    je short FUNCTION_2E0F1
    cmp eax, ecx
    je short FUNCTION_2E0F1
    inc eax
    jmp short .branch_c
