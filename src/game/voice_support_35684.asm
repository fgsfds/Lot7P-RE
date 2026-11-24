bits 32

; Voice support operation at original retail campaign entry 0x35684; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35684:
    push ebp
    mov ebp, esp
    cmp eax, 1
    jne short .branch_1f
    mov eax, STATE_3318
    call SET_VOICE_CALLBACK_ALTERNATE
    test eax, eax
    je short .branch_40
    mov eax, 8
    mov esp, ebp
    pop ebp
    ret
.branch_1f:
    cmp eax, 2
    jne short .branch_3b
    mov eax, STATE_331C
    call SET_VOICE_CALLBACK_ALTERNATE
    test eax, eax
    je short .branch_40
    mov eax, 8
    mov esp, ebp
    pop ebp
    ret
.branch_3b:
    mov eax, 0xd
.branch_40:
    mov esp, ebp
    pop ebp
    ret
