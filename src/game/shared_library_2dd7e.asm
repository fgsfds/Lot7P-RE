bits 32

; Shared runtime/library entry at retail campaign 0x2dd7e; retain register, stack, callback, and shared-exit contracts.
shared_library_2dd7e:
.branch_0:
    push edx
    mov edx, eax
    test byte [eax + 0xd], 0x20
    jne short .branch_23
    mov eax, dword [eax + 0x10]
    call FUNCTION_2E945
    test eax, eax
    je short .branch_23
    or byte [edx + 0xd], 0x20
    test byte [edx + 0xd], 7
    jne short .branch_23
    or byte [edx + 0xd], 2
.branch_23:
    pop edx
    ret
