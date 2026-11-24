bits 32

; Music engine operation at original retail campaign entry 0x323fc; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_323fc:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov edx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, edx
    mov ebx, eax
    shl ebx, 5
    add ebx, eax
    add ebx, strict dword MUSIC_CHANNELS
    mov ah, byte [ebx + 0x13]
    test ah, 1
    je near .branch_135
    mov cl, ah
    and cl, 0xf1
    mov byte [ebx + 0x13], cl
    mov ch, cl
    xor eax, eax
    or ch, 0xc
    mov ax, word [VOICE_SELECT_PORT]
    mov byte [ebx + 0x13], ch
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
    xor eax, eax
    mov edx, 0x89
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    shr eax, 8
    cmp eax, 5
    jbe near .branch_135
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ebx + 0x15], 0x40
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
    mov edx, 0x3f
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x15]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x15]
    call WRITE_PORT_BYTE
.branch_135:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
