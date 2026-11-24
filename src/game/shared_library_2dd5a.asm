bits 32

; Shared runtime/library entry at retail campaign 0x2dd5a; retain register, stack, callback, and shared-exit contracts.
shared_library_2dd5a:
.branch_0:
    push ebx
    push edx
    mov ebx, eax
    mov edx, STATE_F3520
.branch_9:
    mov eax, dword [edx]
    test eax, eax
    je short .branch_21
    cmp ebx, dword [eax + 4]
    je short .branch_18
    mov edx, eax
    jmp short .branch_9
.branch_18:
    mov ebx, dword [eax]
    mov dword [edx], ebx
    call FUNCTION_23A08
.branch_21:
    pop edx
    pop ebx
    ret
