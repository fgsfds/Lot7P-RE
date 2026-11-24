bits 32

; Music engine operation at original retail campaign entry 0x33424; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_33424:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    sub esp, 8
    mov edx, eax
    shl eax, 5
    mov ebx, MUSIC_CHANNELS
    add eax, edx
    add ebx, eax
    test byte [ebx + 0x13], 1
    je near .branch_3e2
    mov cl, byte [ebx + 0x15]
    xor eax, eax
    and cl, 0x5f
    mov ax, word [VOICE_SELECT_PORT]
    mov byte [ebx + 0x15], cl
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
    and eax, strict dword 0xffff
    sar eax, 8
    mov ch, byte [ebx + 0x16]
    mov byte [ebp - 0x14], al
    test ch, ch
    je short .branch_b5
    mov al, ch
    dec al
    mov byte [ebx + 0x1b], al
    mov al, 1
    mov byte [ebx + 0x16], 0
    mov byte [ebp - 0x10], al
    jmp short .branch_c0
.branch_b5:
    mov dl, byte [ebx + 0x1b]
    inc dl
    mov byte [ebp - 0x10], ch
    mov byte [ebx + 0x1b], dl
.branch_c0:
    xor ecx, ecx
    mov cl, byte [ebx + 0x1b]
    cmp ecx, 6
    jl near .branch_1d6
    cmp byte [ebp - 0x10], 0
    jne short .branch_da
    mov al, byte [ebx + 0x1f]
    mov byte [ebx + 0x20], al
.branch_da:
    mov al, byte [ebx + 0x14]
    mov cl, byte [ebx + 0x13]
    and al, 0xd7
    and cl, 0xf1
    mov byte [ebx + 0x14], al
    mov ah, al
    mov byte [ebx + 0x13], cl
    or ah, 0x20
    mov ch, cl
    mov byte [ebx + 0x14], ah
    or ch, 0xc
    mov eax, dword [ebx]
    mov byte [ebx + 0x13], ch
    test byte [eax + 0x48], 0x10
    je short .branch_148
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dx, word [edx + 0x1e]
    xor eax, eax
    and edx, strict dword 0xffff
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 2
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dx, word [edx + 0x20]
    jmp short .branch_18b
.branch_148:
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dx, word [edx + 0x2a]
    xor eax, eax
    and edx, strict dword 0xffff
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 4
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dx, word [edx + 0x2c]
.branch_18b:
    xor eax, eax
    and edx, strict dword 0xffff
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x14]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x14]
    jmp near .branch_395
.branch_1d6:
    cmp ecx, 3
    jne near .branch_2eb
    mov eax, dword [ebx]
    test byte [eax + 0x48], 0x20
    je near .branch_2eb
    mov al, byte [ebx + 0x13]
    test al, 4
    jne near .branch_2eb
    mov ah, al
    or ah, 2
    mov dl, byte [ebp - 0x10]
    mov byte [ebx + 0x13], ah
    test dl, dl
    jne short .branch_20b
    mov al, byte [ebx + 0x1f]
    mov byte [ebx + 0x20], al
.branch_20b:
    mov eax, dword [ebx]
    mov al, byte [eax + 0x3e]
    mov byte [ebx + 0x1e], al
    mov eax, dword [ebx]
    cmp byte [eax + 0x44], 0
    jne short .branch_237
    xor edx, edx
    mov dl, byte [ebx + 0x1d]
    lea eax, [edx*8]
    add eax, edx
    cmp byte [nosplit eax*2 + STATE_F5B4A], 0
    je near .branch_39a
.branch_237:
    xor eax, eax
    mov edx, 0x89
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    and eax, strict dword 0xffff
    xor edx, edx
    sar eax, 4
    mov dl, byte [ebx + 0xe]
    and eax, strict dword 0xffff
    cmp eax, edx
    jle short .branch_272
    or byte [ebx + 0x15], 0x40
    jmp short .branch_276
.branch_272:
    and byte [ebx + 0x15], 0xbf
.branch_276:
    xor eax, eax
    mov edx, 6
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0x10]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0xe]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ebx + 0xf]
    call WRITE_PORT_BYTE
    or byte [ebx + 0x15], 0x18
    jmp near .branch_39a
.branch_2eb:
    mov dl, byte [ebx + 0x15]
    xor eax, eax
    or dl, 0x20
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ebx + 0x15], dl
    mov edx, 6
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dl, byte [ecx + edx + 0x36]
    xor eax, eax
    and edx, strict dword 0xff
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    cmp byte [ebp - 0x10], 0
    je short .branch_32c
    xor ch, ch
    mov cl, byte [ebx + 0x1f]
    jmp short .branch_35c
.branch_32c:
    mov al, byte [ebx + 0x1f]
    mov byte [ebx + 0x20], al
    mov eax, dword [ebx]
    xor edx, edx
    mov dl, byte [ecx + eax + 0x3c]
    xor eax, eax
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov ecx, 0xff
    xor edx, edx
    div ecx
    mov ecx, eax
    cmp ax, strict word 5
    jae short .branch_359
    mov ecx, 5
.branch_359:
    mov byte [ebx + 0x1f], cl
.branch_35c:
    xor ah, ah
    mov al, byte [ebp - 0x14]
    cmp ax, cx
    jb short .branch_373
    or byte [ebx + 0x15], 0x40
    xor eax, eax
    mov edx, 7
    jmp short .branch_37e
.branch_373:
    and byte [ebx + 0x15], 0xbf
    xor eax, eax
    mov edx, 8
.branch_37e:
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, cl
.branch_395:
    call WRITE_PORT_BYTE
.branch_39a:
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
    mov eax, 1
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_3e2:
    xor eax, eax
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
