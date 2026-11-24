bits 32

; Shared runtime/library entry at retail campaign 0x2e08d; retain register, stack, callback, and shared-exit contracts.
shared_library_2e08d:
.branch_0:
    mov byte [edx + 0x14], 0
.branch_4:
    cmp byte [eax], 0x2d
    jne short .branch_f
    or byte [edx + 0x14], 8
    jmp short .branch_43
.branch_f:
    cmp byte [eax], 0x23
    jne short .branch_1a
    or byte [edx + 0x14], 1
    jmp short .branch_43
.branch_1a:
    cmp byte [eax], 0x2b
    jne short .branch_29
    or byte [edx + 0x14], 4
    and byte [edx + 0x14], 0xfd
    jmp short .branch_43
.branch_29:
    cmp byte [eax], 0x20
    jne short .branch_3a
    test byte [edx + 0x14], 4
    jne short .branch_43
    or byte [edx + 0x14], 2
    jmp short .branch_43
.branch_3a:
    cmp byte [eax], 0x30
    jne short FUNCTION_2E08C
    mov byte [edx + 0x16], 0x30
.branch_43:
    inc eax
    jmp short .branch_4
