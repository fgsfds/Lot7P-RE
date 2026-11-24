bits 32

; Voice support operation at original retail campaign entry 0x356c8; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_356c8:
    push ebp
    mov ebp, esp
    push edx
    mov edx, eax
    mov eax, STATE_3324
    call SET_VOICE_CALLBACK_ALTERNATE
    test eax, eax
    je short .branch_19
    mov eax, 8
.branch_19:
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    nop
