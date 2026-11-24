bits 32

; Music engine operation at original retail campaign entry 0x32540; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_32540:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov edx, eax
    shl eax, 5
    mov ebx, MUSIC_CHANNELS
    add eax, edx
    add ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    test byte [ebx + 0x13], 1
    je short .branch_90
    xor eax, eax
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x8d
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 3
    jne short .branch_5f
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, 1
    jmp short .branch_99
.branch_5f:
    xor eax, eax
    mov edx, 0x80
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 3
    jne short .branch_90
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, 1
    jmp short .branch_99
.branch_90:
    call VOICE_LEAVE_CRITICAL
    popfw
    xor eax, eax
.branch_99:
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
