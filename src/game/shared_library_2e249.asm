bits 32

; Shared runtime/library entry at retail campaign 0x2e249; retain register, stack, callback, and shared-exit contracts.
shared_library_2e249:
.branch_0:
    call dword [FLOAT_OUTPUT_CALLBACK]
    ret
