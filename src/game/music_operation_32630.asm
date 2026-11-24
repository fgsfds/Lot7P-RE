bits 32

; Music engine operation at original retail campaign entry 0x32630; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_32630:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, ebx
    mov ecx, eax
    shl ecx, 5
    add ecx, eax
    add ecx, strict dword MUSIC_CHANNELS
    test byte [ecx + 0x13], 1
    je near .branch_ed
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
.branch_38:
    xor eax, eax
    mov edx, 0x8d
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 3
    je short .branch_38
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
    mov byte [ecx + 0x13], 0
    mov eax, ebx
    mov byte [ecx + 0x16], 0
    xor dl, dl
    call FUNCTION_362FC
    mov byte [ebx*4 + STATE_F5ABC], dl
    mov byte [ebx*4 + STATE_F5ABD], dl
    mov eax, dword [ecx]
    cmp byte [eax + 0x47], 0
    jne short .branch_d6
    mov cl, byte [ecx + 0x1d]
    and ecx, strict dword 0xff
    lea ebx, [ecx*8]
    add ebx, ecx
    cmp byte [nosplit ebx*2 + STATE_F5B47], 0
    je short .branch_ed
.branch_d6:
    mov dx, word [STATE_F5D80]
    dec dx
    mov word [STATE_F5D80], dx
    jne short .branch_ed
    call FUNCTION_320A8
.branch_ed:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
