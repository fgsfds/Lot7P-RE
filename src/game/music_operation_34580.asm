bits 32

; Configure voice count and port state, preserving interrupt flags and register writes.
music_operation_34580:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    cmp eax, 0xe
    jge short .branch_12
    mov ebx, 0xe
.branch_12:
    cmp ebx, 0x20
    jle short .branch_1c
    mov ebx, 0x20
.branch_1c:
    mov edx, 0x20
    pushfw
    cli
    mov word [VOICE_COUNT], dx
    xor eax, eax
    mov edx, 0x4c
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, 0x4c
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 1
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, 0xe
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov al, byte [VOICE_COUNT]
    dec al
    xor edx, edx
    or al, 0xc0
    mov dl, al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    xor ecx, ecx
    call WRITE_PORT_BYTE
    call FUNCTION_33F20
    jmp near .branch_29b
.branch_bc:
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_SELECT_PORT]
    mov dx, cx
    call WRITE_PORT_BYTE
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
    mov edx, 2
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 4
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 6
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x3f
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xfb
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 9
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x500
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0xa
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0xb
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x6000
    mov ax, word [STATE_32E8]
    inc ecx
    call FUNCTION_25F7E
.branch_29b:
    cmp cx, word [VOICE_COUNT]
    jb near .branch_bc
    call FUNCTION_33F20
    mov word [VOICE_COUNT], bx
    xor eax, eax
    mov edx, 0xe
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov al, byte [VOICE_COUNT]
    dec al
    xor edx, edx
    or al, 0xc0
    mov dl, al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call FUNCTION_33F20
    xor eax, eax
    mov edx, 0x4c
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    call VOICE_IO_DELAY
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
