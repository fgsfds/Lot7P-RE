bits 32

; Shared runtime/library entry at retail campaign 0x2dc62; retain register, stack, callback, and shared-exit contracts.
shared_library_2dc62:
.branch_0:
    push ebx
    push edx
    mov ebx, dword [STATE_F349C]
    mov edx, ebx
    mov dword [STATE_F349C], 0x20
    shl edx, 2
.branch_17:
    test edx, edx
    je short .branch_29
    sub edx, 4
    mov eax, dword [edx + STATE_F34A0]
    dec ebx
    call eax
    jmp short .branch_17
.branch_29:
    pop edx
    pop ebx
    ret
