bits 32

; Music driver operation at original retail campaign entry 0x34100; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_34100:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor ebx, ebx
    cmp bx, word [VOICE_COUNT]
    jb short .branch_1f
    xor ebx, ebx
    jmp near .branch_184
.branch_1f:
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_SELECT_PORT]
    mov dx, bx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, 0x89
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    shr eax, 8
    cmp eax, 5
    jbe short .branch_104
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 6
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 1
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x40
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
.branch_104:
    inc ebx
    cmp bx, word [VOICE_COUNT]
    jb near .branch_1f
    xor ebx, ebx
    jmp short .branch_184
.branch_116:
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_SELECT_PORT]
    mov dx, bx
    call WRITE_PORT_BYTE
.branch_128:
    xor eax, eax
    mov edx, 0x8d
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 3
    je short .branch_128
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_DATA_PORT]
    inc ebx
    call WRITE_PORT_BYTE
.branch_184:
    cmp bx, word [VOICE_COUNT]
    jb short .branch_116
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    nop
