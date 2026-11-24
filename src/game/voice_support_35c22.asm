bits 32

; Decrement critical depth and service pending voice flags when it reaches zero.
voice_support_35c22:
    pushfw
    cli
    dec word [VOICE_CRITICAL_DEPTH]
    cmp word [VOICE_CRITICAL_DEPTH], 0
    jne short .branch_33
    nop
    nop
    nop
    nop
.branch_18:
    test byte [VOICE_PENDING_FLAGS], 6
    je short .branch_33
    nop
    nop
    nop
    nop
    and byte [VOICE_PENDING_FLAGS], 0xfd
    call FUNCTION_357E0
    jmp short .branch_18
.branch_33:
    popfw
    ret
