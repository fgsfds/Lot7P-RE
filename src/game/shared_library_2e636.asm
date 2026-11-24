bits 32

; Shared runtime/library entry at retail campaign 0x2e636; retain register, stack, callback, and shared-exit contracts.
shared_library_2e636:
.branch_0:
    push edx
    mov edx, eax
.branch_3:
    cmp byte [edx], 0
    je short .branch_16
    xor eax, eax
    mov al, byte [edx]
    call FUNCTION_2F414
    mov byte [edx], al
    inc edx
    jmp short .branch_3
.branch_16:
    pop edx
    ret
