bits 32

; Music engine operation at original retail campaign entry 0x32dd0; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_32dd0:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x10
    mov dword [ebp - 0x1c], eax
    lea ebx, [edx*8]
    add ebx, edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    test byte [nosplit ebx*2 + MUSIC_NOTE_RECORDS], 1
    je short .branch_56
    xor ebx, ebx
.branch_2a:
    lea eax, [ebx*4]
    mov cl, byte [eax + STATE_F5ABD]
    cmp cl, byte [ebp - 0x1c]
    jne short .branch_4b
    cmp dl, byte [eax + STATE_F5ABE]
    jne short .branch_4b
    or byte [eax + STATE_F5ABC], 1
.branch_4b:
    inc ebx
    cmp ebx, 0x20
    jl short .branch_2a
    jmp near .branch_51e
.branch_56:
    xor esi, esi
.branch_58:
    lea eax, [esi*4]
    mov bl, byte [eax + STATE_F5ABD]
    cmp bl, byte [ebp - 0x1c]
    jne short .branch_72
    cmp dl, byte [eax + STATE_F5ABE]
    je short .branch_78
.branch_72:
    inc esi
    cmp esi, 0x20
    jl short .branch_58
.branch_78:
    cmp esi, 0x20
    je near .branch_51e
    xor edi, edi
.branch_83:
    lea ecx, [nosplit edi*2]
    mov ecx, dword [ecx + esi*8 + STATE_F59BA]
    sar ecx, 0x10
    cmp ecx, -1
    je near .branch_514
    mov eax, ecx
    shl eax, 5
    mov ebx, MUSIC_CHANNELS
    add eax, ecx
    mov edx, 0x20
    add ebx, eax
    mov eax, ecx
    call FUNCTION_36334
    mov al, byte [ebx + 0x13]
    test al, 1
    je near .branch_514
    test al, 4
    jne near .branch_514
    and byte [ecx*4 + STATE_F5ABC], 0xfe
    xor dh, dh
    mov byte [ecx*4 + STATE_F5ABD], dh
    mov al, byte [ebx + 0x13]
    and al, 0xf9
    mov ah, al
    or ah, 4
    mov byte [ebx + 0x13], ah
    mov eax, dword [ebx]
    test byte [eax + 0x48], 0x40
    jne near .branch_1fa
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
    mov dh, byte [ebx + 0x14]
    and dh, 0xd7
    mov al, dh
    or al, 0x20
    mov byte [ebx + 0x14], al
    mov eax, dword [ebx]
    test byte [eax + 0x48], 0x10
    je short .branch_162
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov eax, dword [ebx]
    mov ax, word [eax + 0x1e]
    and eax, strict dword 0xffff
    mov dword [ebp - 0x20], eax
    xor eax, eax
    mov edx, dword [ebp - 0x20]
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 2
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov eax, dword [ebx]
    mov ax, word [eax + 0x20]
    jmp short .branch_1aa
.branch_162:
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov eax, dword [ebx]
    mov ax, word [eax + 0x2a]
    and eax, strict dword 0xffff
    mov dword [ebp - 0x20], eax
    xor eax, eax
    mov edx, dword [ebp - 0x20]
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 4
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov eax, dword [ebx]
    mov ax, word [eax + 0x2c]
.branch_1aa:
    and eax, strict dword 0xffff
    mov dword [ebp - 0x20], eax
    xor eax, eax
    mov edx, dword [ebp - 0x20]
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
    call WRITE_PORT_BYTE
.branch_1fa:
    mov eax, dword [ebx]
    mov dh, byte [eax + 0x48]
    test dh, 0x40
    je short .branch_20d
    test dh, 0x80
    je near .branch_307
.branch_20d:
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
    mov dh, byte [ebx + 0x15]
    mov byte [ebx + 0x1b], 5
    xor eax, eax
    or dh, 0x60
    mov ax, word [VOICE_REGISTER_PORT]
    mov cl, dh
    and cl, 0xe7
    mov edx, 0x89
    mov byte [ebx + 0x15], cl
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    and eax, strict dword 0xffff
    sar eax, 8
    mov ecx, eax
    cmp byte [ebx + 0x1e], 0
    jne short .branch_2b2
    mov dx, word [ebx + 0x11]
    test dx, dx
    je short .branch_2b2
    xor eax, eax
    mov ax, dx
    mov dword [ebp - 0x20], eax
    xor eax, eax
    mov ax, cx
    mov dword [ebp - 0x18], eax
    mov edx, dword [ebp - 0x18]
    shl eax, 8
    sub eax, edx
    xor edx, edx
    div dword [ebp - 0x20]
    mov byte [ebx + 0x1e], al
.branch_2b2:
    mov edx, 6
    xor eax, eax
    mov byte [ebx + 0x1f], 5
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ebx + 0x20], cl
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dl, byte [edx + 0x3b]
    xor eax, eax
    and edx, strict dword 0xff
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_DATA_PORT]
    jmp near .branch_4d4
.branch_307:
    test dh, 0x20
    je near .branch_514
    xor eax, eax
    mov edx, ecx
    mov ax, word [VOICE_SELECT_PORT]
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
    cmp byte [ebx + 0x1b], 3
    jae short .branch_364
    mov byte [ebx + 0x1b], 3
.branch_364:
    mov cl, byte [ebx + 0x15]
    or cl, 0x20
    mov edx, 6
    mov byte [ebx + 0x15], cl
    mov ch, cl
    xor eax, eax
    and ch, 0xe7
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ebx + 0x15], ch
    call WRITE_PORT_BYTE
    mov edx, dword [ebx]
    mov dl, byte [edx + 0x39]
    xor eax, eax
    and edx, strict dword 0xff
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x89
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32E8]
    call READ_PORT_WORD
    mov ecx, eax
    mov al, byte [ebx + 0x1e]
    shr cx, 8
    test al, al
    jne short .branch_3f3
    cmp word [ebx + 0x11], 0
    je short .branch_3f3
    xor eax, eax
    mov ax, word [ebx + 0x11]
    mov dword [ebp - 0x20], eax
    xor eax, eax
    mov ax, cx
    mov dword [ebp - 0x18], eax
    mov edx, dword [ebp - 0x18]
    shl eax, 8
    sub eax, edx
    xor edx, edx
    div dword [ebp - 0x20]
    mov byte [ebx + 0x1e], al
.branch_3f3:
    mov eax, dword [ebx]
    mov byte [ebx + 0x20], cl
    mov al, byte [eax + 0x3f]
    and eax, strict dword 0xff
    mov dword [ebp - 0x18], eax
    xor eax, eax
    mov edx, dword [ebp - 0x18]
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov dword [ebp - 0x18], 0xff
    xor edx, edx
    div dword [ebp - 0x18]
    mov dword [ebp - 0x14], eax
    cmp eax, 5
    jae short .branch_42a
    mov dword [ebp - 0x14], 5
.branch_42a:
    xor eax, eax
    mov edx, dword [ebp - 0x14]
    mov al, cl
    cmp eax, edx
    jae short .branch_483
    and byte [ebx + 0x15], 0xbf
    xor eax, eax
    mov edx, 7
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dx, cx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov al, byte [ebp - 0x14]
    xor edx, edx
    mov dl, al
    mov byte [ebx + 0x1f], al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    jmp short .branch_4d4
.branch_483:
    mov dl, byte [ebx + 0x15]
    xor eax, eax
    or dl, 0x40
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ebx + 0x15], dl
    mov edx, 7
    call WRITE_PORT_BYTE
    mov al, byte [ebp - 0x14]
    xor edx, edx
    mov dl, al
    mov byte [ebx + 0x1f], al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 8
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dx, cx
.branch_4d4:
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
.branch_514:
    inc edi
    cmp edi, 4
    jl near .branch_83
.branch_51e:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
