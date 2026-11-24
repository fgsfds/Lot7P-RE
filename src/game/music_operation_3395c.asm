bits 32

; Music driver operation at original retail campaign entry 0x3395c; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_3395c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov ebx, eax
    mov dword [ebp - 0x10], edx
    lea eax, [edx*8]
    add eax, edx
    add eax, eax
    cmp ebx, -1
    jne short .branch_2a
    mov byte [eax + STATE_F5B46], 0x10
    jmp near .branch_99
.branch_2a:
    mov esi, MUSIC_CHANNELS
    sar ebx, 3
    xor ecx, ecx
    mov byte [eax + STATE_F5B46], bl
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    jmp short .branch_86
.branch_44:
    test byte [esi + 0x13], 1
    je short .branch_82
    mov al, byte [esi + 0x1d]
    cmp al, byte [ebp - 0x10]
    jne short .branch_82
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xc
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
.branch_82:
    inc ecx
    add esi, 0x21
.branch_86:
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    cmp ecx, eax
    jb short .branch_44
    call VOICE_LEAVE_CRITICAL
    popfw
.branch_99:
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
