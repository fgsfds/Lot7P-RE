bits 32

; Music driver operation at original retail campaign entry 0x33a00; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33a00:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ecx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ebx, MUSIC_CHANNELS
    xor edx, edx
    jmp short .branch_2f
.branch_19:
    test byte [ebx + 0x13], 1
    je short .branch_2b
    cmp cl, byte [ebx + 0x1d]
    jne short .branch_2b
    mov eax, edx
    call MUSIC_OPERATION_323FC
.branch_2b:
    inc edx
    add ebx, 0x21
.branch_2f:
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    cmp edx, eax
    jb short .branch_19
    mov ebx, MUSIC_CHANNELS
    xor edx, edx
    jmp short .branch_5a
.branch_44:
    test byte [ebx + 0x13], 1
    je short .branch_56
    cmp cl, byte [ebx + 0x1d]
    jne short .branch_56
    mov eax, edx
    call MUSIC_OPERATION_32630
.branch_56:
    inc edx
    add ebx, 0x21
.branch_5a:
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    cmp edx, eax
    jb short .branch_44
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
