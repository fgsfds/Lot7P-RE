bits 32

; Shared runtime/library entry at retail campaign 0x2dc8e; retain register, stack, callback, and shared-exit contracts.
shared_library_2dc8e:
.branch_0:
    push edx
    mov dword [STATE_1C30], CODE_2DC62
    cmp dword [STATE_F349C], 0x20
    jge short .branch_2b
    mov edx, dword [STATE_F349C]
    inc dword [STATE_F349C]
    mov dword [edx*4 + STATE_F34A0], eax
    xor eax, eax
    jmp short .branch_30
.branch_2b:
    mov eax, 0xffffffff
.branch_30:
    pop edx
    ret
