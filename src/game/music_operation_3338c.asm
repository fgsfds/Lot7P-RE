bits 32

; Music engine operation at original retail campaign entry 0x3338c; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_3338c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    mov ecx, eax
    shl ecx, 5
    add ecx, eax
    add ecx, strict dword MUSIC_CHANNELS
    test byte [ecx + 0x13], 1
    je short .branch_8c
    mov dl, byte [ecx + 0x14]
    xor eax, eax
    and dl, 0x5f
    mov ax, word [VOICE_SELECT_PORT]
    mov byte [ecx + 0x14], dl
    mov edx, ebx
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x14]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x14]
    call WRITE_PORT_BYTE
    test byte [ecx + 0x13], 8
    je short .branch_85
    cmp byte [ecx + 0x1b], 0
    je short .branch_85
    mov eax, ebx
    call MUSIC_OPERATION_323FC
    mov eax, ebx
    call MUSIC_OPERATION_32630
.branch_85:
    mov eax, 1
    jmp short .branch_8e
.branch_8c:
    xor eax, eax
.branch_8e:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
