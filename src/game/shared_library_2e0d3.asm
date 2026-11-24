bits 32

; Shared runtime/library entry at retail campaign 0x2e0d3; retain register, stack, callback, and shared-exit contracts.
shared_library_2e0d3:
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
    inc edx
    cmp byte es:[ebx], 0
    je short .branch_1e
    cmp eax, ecx
    je short .branch_1e
    inc eax
    jmp short .branch_c
.branch_1e:
    pop es
    pop esi
    pop ecx
    ret
