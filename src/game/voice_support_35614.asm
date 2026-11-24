bits 32

; Voice support operation at original retail campaign entry 0x35614; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35614:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov ebx, eax
    mov edx, eax
    mov eax, VOICE_CALLBACK_SLOT_2
    call SET_VOICE_CALLBACK
    test eax, eax
    je short .branch_2e
    mov eax, VOICE_CALLBACK_SLOT_3
    mov edx, ebx
    call SET_VOICE_CALLBACK
    test eax, eax
    je short .branch_2e
    mov eax, 8
    jmp short .branch_30
.branch_2e:
    xor eax, eax
.branch_30:
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    nop
