bits 32

; Music engine operation at original retail campaign entry 0x327a8; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_327a8:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 0x38
    mov dword [ebp - 0x10], eax
    mov dword [ebp - 0x28], edx
    mov dword [ebp - 0x18], ebx
    mov dword [ebp - 0x14], ecx
    test ecx, ecx
    jne short .branch_27
    mov edx, dword [ebp + 8]
    mov eax, ebx
    call MUSIC_OPERATION_32DD0
    jmp near .branch_61d
.branch_27:
    mov eax, dword [ebp + 8]
    lea ebx, [eax*8]
    add ebx, eax
    mov edi, MUSIC_NOTE_RECORDS
    add ebx, ebx
    add edi, ebx
    cmp dword [ebp - 0x10], 0
    jne short .branch_48
    mov eax, dword [edi + 6]
    mov dword [ebp - 0x10], eax
.branch_48:
    mov ecx, dword [ebp - 0x10]
    test ecx, ecx
    je near .branch_61d
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    movsx eax, word [ecx]
    mov esi, 0xffffffff
    mov dword [ebp - 0x1c], eax
    xor eax, eax
    mov dword [ebp - 0x40], esi
    mov dword [ebp - 0x2c], eax
    mov eax, dword [ebp - 0x2c]
    cmp eax, dword [ebp - 0x1c]
    jl short .branch_7d
    xor ecx, ecx
    jmp near .branch_611
.branch_7d:
    mov eax, dword [ebp - 0x2c]
    mov edx, 0xffffffff
    shl eax, 2
    mov ebx, dword [ebp - 0x10]
    mov dword [eax + ebp - 0x40], edx
    add eax, ebx
    mov esi, dword [eax + 2]
    cmp word [esi + 0x1c], 0x400
    je short .branch_aa
    mov edx, dword [ebp - 0x18]
    mov eax, esi
    call MUSIC_OPERATION_32384
    mov ebx, eax
    jmp short .branch_b4
.branch_aa:
    mov ebx, dword [ebp - 0x18]
    mov ebx, dword [ebx*4 + STATE_34E8]
.branch_b4:
    mov eax, dword [ebp - 0x10]
    cmp word [eax + 0x1a], 0x400
    je short .branch_105
    xor ecx, ecx
    cmp ebx, strict dword 0x80000
    jl short .branch_e1
    sar ebx, 4
    mov ecx, 1
    cmp ebx, strict dword 0x80000
    jl short .branch_e1
    mov ecx, 2
    sar ebx, 4
.branch_e1:
    mov edx, dword [ebp - 0x10]
    xor eax, eax
    mov ax, word [edx + 0x1a]
    imul ebx, eax
    add ebx, strict dword 0x200
    shr ebx, 0xa
    test ecx, ecx
    je short .branch_fe
    shl ebx, 4
    dec ecx
.branch_fe:
    test ecx, ecx
    je short .branch_105
    shl ebx, 4
.branch_105:
    mov eax, dword [ebp - 0x2c]
    mov edx, dword [ebp - 0x10]
    add eax, eax
    add eax, edx
    mov eax, dword [eax + 0x10]
    sar eax, 0x10
    mov dword [ebp - 0x24], eax
    xor eax, eax
    jmp short .branch_140
.branch_11c:
    mov ecx, dword [esi + 0xc]
    lea edx, [esi + 0x49]
    cmp ebx, ecx
    jg short .branch_13d
    cmp ebx, dword [esi + 8]
    jl short .branch_13d
    mov ecx, dword [ebp - 0x24]
    dec ecx
    cmp eax, ecx
    jge short .branch_145
    cmp ebx, dword [edx + 0xc]
    jg short .branch_145
    cmp ebx, dword [edx + 8]
    jl short .branch_145
.branch_13d:
    mov esi, edx
    inc eax
.branch_140:
    cmp eax, dword [ebp - 0x24]
    jl short .branch_11c
.branch_145:
    cmp eax, dword [ebp - 0x24]
    je near .branch_5b0
    mov edx, MUSIC_CALLBACK_3272C
    mov eax, dword [ebp - 0x28]
    call FUNCTION_3618C
    mov dword [ebp - 0x20], eax
    cmp eax, -1
    je near .branch_5b0
    mov edx, dword [ebp - 0x2c]
    mov cl, byte [ebp - 0x18]
    mov dword [ebp + edx*4 - 0x40], eax
    mov byte [eax*4 + STATE_F5ABD], cl
    mov cl, byte [ebp + 8]
    xor dl, dl
    mov byte [eax*4 + STATE_F5ABE], cl
    mov byte [eax*4 + STATE_F5ABC], dl
    mov edx, eax
    shl eax, 5
    mov ecx, MUSIC_CHANNELS
    add eax, edx
    add ecx, eax
    mov al, byte [ebp + 8]
    mov byte [ecx + 0x1d], al
    mov eax, dword [ebp - 0x14]
    cmp eax, 1
    jge short .branch_1b0
    mov dword [ebp - 0x14], 1
    jmp short .branch_1bc
.branch_1b0:
    cmp eax, 0x7f
    jle short .branch_1bc
    mov dword [ebp - 0x14], 0x7f
.branch_1bc:
    mov al, byte [ebp - 0x14]
    mov dh, byte [STATE_30E0]
    mov byte [ecx + 0x1c], al
    test dh, dh
    je short .branch_20e
    xor eax, eax
    mov ax, word [edi + 4]
    mov eax, dword [nosplit eax*2 + STATE_F5D7A]
    sar eax, 0x10
    mov edx, dword [ebp - 0x14]
    mov dword [ebp - 0x30], eax
    xor eax, eax
    mov al, byte [edx + STATE_3468]
    mov dword [ebp - 0xc], eax
    mov eax, dword [ebp - 0x30]
    mov edx, dword [ebp - 0xc]
    imul eax, edx
    mov dword [ebp - 0xc], eax
    xor eax, eax
    mov al, byte [edi + 1]
    mov al, byte [eax + STATE_3468]
    mov edx, dword [ebp - 0xc]
    and eax, strict dword 0xff
    jmp short .branch_234
.branch_20e:
    xor eax, eax
    mov ax, word [edi + 4]
    mov edx, dword [ebp - 0x14]
    mov eax, dword [nosplit eax*2 + STATE_F5D7A]
    add edx, strict dword 0x80
    sar eax, 0x10
    imul edx, eax
    xor eax, eax
    mov al, byte [edi + 1]
    add eax, strict dword 0x80
.branch_234:
    imul edx, eax
    mov dword [ebp - 0xc], 0xfe01
    mov eax, edx
    sar edx, 0x1f
    idiv dword [ebp - 0xc]
    mov word [ecx + 0x11], ax
    xor eax, eax
    mov dword [ecx], esi
    mov ax, word [esi + 0x2e]
    mov edx, dword [esi + 0x10]
    call MUSIC_OPERATION_32344
    mov word [ecx + 8], ax
    cmp word [edi + 2], 0x400
    jne short .branch_26c
    mov ax, word [ecx + 8]
    jmp short .branch_27e
.branch_26c:
    xor eax, eax
    xor edx, edx
    mov ax, word [ecx + 8]
    mov dx, word [edi + 2]
    imul eax, edx
    shr eax, 0xa
.branch_27e:
    mov word [ecx + 0xa], ax
    xor eax, eax
    mov edx, dword [ebp - 0x20]
    mov ax, word [VOICE_SELECT_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 1
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, word [ecx + 0xa]
    mov ax, word [STATE_32E8]
    add edx, edx
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0xc
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov bl, byte [edi + 0xa]
    cmp bl, 0x10
    je short .branch_2e1
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, bl
    jmp short .branch_2ee
.branch_2e1:
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [esi + 0x35]
.branch_2ee:
    call WRITE_PORT_BYTE
    mov byte [ecx + 0x14], 0
    mov byte [ecx + 0x15], 0
    test byte [esi + 0x48], 4
    je short .branch_305
    or byte [ecx + 0x14], 8
.branch_305:
    test byte [esi + 0x48], 1
    je short .branch_30f
    or byte [ecx + 0x14], 4
.branch_30f:
    test byte [esi + 0x48], 8
    je short .branch_319
    or byte [ecx + 0x14], 0x10
.branch_319:
    test byte [esi + 0x48], 0x10
    je short .branch_36a
    or byte [ecx + 0x14], 0x40
    xor eax, eax
    mov edx, 0xb
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x2a]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0xa
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x2c]
    jmp short .branch_3af
.branch_36a:
    xor eax, eax
    mov edx, 0xb
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x1e]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0xa
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x20]
.branch_3af:
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 3
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x22]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 2
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x24]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 5
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x26]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 4
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, word [esi + 0x28]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 6
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ecx + 0x1b], 0
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [esi + 0x36]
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
    xor edx, edx
    xor eax, eax
    mov dl, byte [esi + 0x3c]
    mov ax, word [ecx + 0x11]
    imul eax, edx
    mov ebx, 0xff
    xor edx, edx
    div ebx
    cmp eax, 5
    jae short .branch_4c7
    mov eax, 5
.branch_4c7:
    mov edx, eax
    xor ebx, ebx
    mov byte [ecx + 0x1e], 0
    mov bx, word [VOICE_DATA_PORT]
    mov byte [ecx + 0x1f], al
    mov eax, ebx
    mov byte [ecx + 0x20], 0
    call WRITE_PORT_BYTE
    or byte [ecx + 0x15], 0x20
    cmp byte [esi + 0x47], 0
    jne short .branch_4f4
    cmp byte [edi + 0xb], 0
    je short .branch_51e
.branch_4f4:
    mov ebx, dword [ebp + 8]
    mov edx, 1
    mov eax, dword [ebp - 0x20]
    call FUNCTION_320B4
    mov dx, word [STATE_F5D80]
    inc edx
    mov word [STATE_F5D80], dx
    cmp dx, 1
    jne short .branch_51e
    call FUNCTION_3208C
.branch_51e:
    cmp byte [esi + 0x44], 0
    jne short .branch_52a
    cmp byte [edi + 0xe], 0
    je short .branch_535
.branch_52a:
    mov edx, dword [ebp + 8]
    mov eax, dword [ebp - 0x20]
    call MUSIC_OPERATION_3221C
.branch_535:
    mov edx, 0xd
    xor eax, eax
    mov byte [ecx + 0x13], 1
    mov ax, word [VOICE_REGISTER_PORT]
    mov byte [ecx + 0x16], 0
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x15]
    call WRITE_PORT_BYTE
    call VOICE_IO_DELAY
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dl, byte [ecx + 0x15]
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
.branch_5b0:
    inc dword [ebp - 0x2c]
    mov eax, dword [ebp - 0x2c]
    cmp eax, dword [ebp - 0x1c]
    jl near .branch_7d
    xor ecx, ecx
    jmp short .branch_611
.branch_5c3:
    cmp dword [ebp + ecx*4 - 0x40], -1
    je short .branch_610
    xor ebx, ebx
    jmp short .branch_5eb
.branch_5ce:
    mov edx, dword [ebp + ecx*4 - 0x40]
    lea eax, [nosplit ebx*2]
    shl edx, 3
    add edx, eax
    mov ax, word [ebp + ebx*4 - 0x40]
    inc ebx
    mov word [edx + STATE_F59BC], ax
.branch_5eb:
    cmp ebx, dword [ebp - 0x1c]
    jl short .branch_5ce
    jmp short .branch_60b
.branch_5f2:
    lea edx, [nosplit ebx*2]
    mov eax, dword [ebp + ecx*4 - 0x40]
    mov esi, 0xffffffff
    inc ebx
    mov word [edx + eax*8 + STATE_F59BC], si
.branch_60b:
    cmp ebx, 4
    jl short .branch_5f2
.branch_610:
    inc ecx
.branch_611:
    cmp ecx, dword [ebp - 0x1c]
    jl short .branch_5c3
    call VOICE_LEAVE_CRITICAL
    popfw
.branch_61d:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 4
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
