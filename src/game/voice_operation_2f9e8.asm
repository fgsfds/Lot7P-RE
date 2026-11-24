bits 32

; Voice runtime operation at the original retail campaign entry 0x2f9e8; retain flags, record fields, and callback ordering.
voice_operation_2f9e8:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    mov ecx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor eax, eax
    and edx, strict dword 0xffff
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov ah, byte [ecx + 0x3f]
    and ah, 0xfc
    mov byte [ecx + 0x3f], ah
    mov al, ah
    xor edx, edx
    or al, 3
    mov dl, al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    mov al, byte [ecx + 0x3f]
    xor edx, edx
    or al, 3
    mov dl, al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x89
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    and eax, strict dword 0xffff
    sar eax, 4
    mov esi, eax
    xor eax, eax
    mov edx, 6
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_DATA_PORT]
    and ebx, strict dword 0xff0
    call WRITE_PORT_BYTE
    cmp bx, 0x50
    jae short .branch_cb
    mov ebx, 0x50
.branch_cb:
    cmp bx, 0xfb0
    jbe short .branch_d7
    mov ebx, 0xfb0
.branch_d7:
    and esi, strict dword 0xff0
    xor eax, eax
    xor edx, edx
    mov ax, si
    mov dx, bx
    cmp eax, edx
    jbe short .branch_13c
    mov dl, byte [ecx + 0x3f]
    xor eax, eax
    or dl, 0x40
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ecx + 0x3f], dl
    mov edx, 7
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, bx
    mov ax, word [VOICE_DATA_PORT]
    sar edx, 4
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xfb
    mov ax, word [VOICE_DATA_PORT]
    jmp short .branch_18d
.branch_13c:
    jae short .branch_1a4
    mov dh, byte [ecx + 0x3f]
    xor eax, eax
    and dh, 0xbf
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ecx + 0x3f], dh
    mov edx, 7
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, bx
    mov ax, word [VOICE_DATA_PORT]
    sar edx, 4
.branch_18d:
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
.branch_1a4:
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x3f]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x3f]
    call WRITE_PORT_BYTE
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop esi
    pop ecx
    pop ebp
    ret
    nop
