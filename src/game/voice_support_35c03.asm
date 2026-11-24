bits 32

; Enter the voice critical section only when its nesting depth is zero.
voice_support_35c03:
    pushfw
    cli
    cmp word [VOICE_CRITICAL_DEPTH], 0
    jne short .branch_19
    call FUNCTION_35BFB
    mov eax, 1
    jmp short .branch_1b
.branch_19:
    db 0x33, 0xc0 ; xor eax, eax (original register encoding)
.branch_1b:
    popfw
    ret
