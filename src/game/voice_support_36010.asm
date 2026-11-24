bits 32

; Voice support operation at original retail campaign entry 0x36010; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_36010:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    pushfw
    cli
    mov edx, 0x1d4c0
.branch_e:
    cmp dword [STATE_336C], 0
    je short .branch_5b
    dec edx
    je short .branch_5b
    xor eax, eax
    cli
    mov ax, word [STATE_32D6]
    call FUNCTION_23650
    test al, 0x80
    jne short .branch_38
    mov bx, word [VOICE_PENDING_FLAGS]
    test bl, 4
    je short .branch_3e
.branch_38:
    call FUNCTION_357E0
    cli
.branch_3e:
    mov cx, word [VOICE_PENDING_FLAGS]
    test cl, 2
    je short .branch_54
    and word [VOICE_PENDING_FLAGS], 0xfffd
    jmp short .branch_38
.branch_54:
    call FUNCTION_35B89
    jmp short .branch_e
.branch_5b:
    popfw
    cmp dword [STATE_336C], 0
    je short .branch_71
    test edx, edx
    jne short .branch_71
    mov eax, 9
    jmp short .branch_73
.branch_71:
    xor eax, eax
.branch_73:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
