bits 32

; Shared runtime/library entry at retail campaign 0x2dcc0; retain register, stack, callback, and shared-exit contracts.
shared_library_2dcc0:
.branch_0:
    cmp eax, 0x41
    jl short .branch_d
    cmp eax, 0x5a
    jg short .branch_d
    add eax, 0x20
.branch_d:
    ret
