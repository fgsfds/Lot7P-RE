bits 32

; Voice runtime operation at the original retail campaign entry 0x2f7ac; retain flags, record fields, and callback ordering.
update_voice_control:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov esi, edx
    imul ebx, eax, 0xdd
    add ebx, strict dword VOICE_RECORDS
    xor ecx, ecx
    mov dl, byte [ebx + 0x3e]
    mov cx, word [VOICE_SELECT_PORT]
    mov byte [ebp - 0x10], dl
    mov edx, eax
    mov eax, ecx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x3f]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x3f]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    test esi, esi
    je short .branch_92
    mov al, byte [ebp - 0x10]
    xor ecx, ecx
    or al, 0x20
    mov cl, al
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_DATA_PORT]
    jmp short .branch_a1
.branch_92:
    xor ecx, ecx
    xor eax, eax
    mov cl, byte [ebp - 0x10]
    mov ax, word [VOICE_DATA_PORT]
    mov edx, ecx
.branch_a1:
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    test byte [ebx + 2], 8
    je near .branch_149
    xor eax, eax
    mov edx, dword [ebx + 0x3f]
    mov ax, word [VOICE_SELECT_PORT]
    sar edx, 0x10
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xd
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x3f]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x3f]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    xor ebx, ebx
    mov ax, word [VOICE_REGISTER_PORT]
    mov bl, byte [ebp - 0x10]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
.branch_149:
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
