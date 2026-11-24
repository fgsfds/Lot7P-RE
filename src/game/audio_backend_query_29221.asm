bits 32

; Audio/library operation at retail campaign 0x29221; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_29221:
; 11 symbolic dispatch code pointers
    dd CODE_BASE + .branch_3c
    dd CODE_BASE + .branch_3c
    dd CODE_BASE + .branch_43
    dd CODE_BASE + .branch_49
    dd CODE_BASE + .branch_4f
    dd CODE_BASE + .branch_55
    dd CODE_BASE + .branch_5b
    dd CODE_BASE + .branch_61
    dd CODE_BASE + .branch_67
    dd CODE_BASE + .branch_71
    dd CODE_BASE + .branch_7b
.branch_2c:
    add eax, 2
    cmp eax, 0xa
    ja short .branch_85
    jmp dword cs:[eax*4 + CODE_29221]
.branch_3c:
    mov eax, dword [STATE_1FB4]
    jmp short .branch_2c
.branch_43:
    mov eax, STATE_CB0
    ret
.branch_49:
    mov eax, STATE_CBD
    ret
.branch_4f:
    mov eax, STATE_CEF
    ret
.branch_55:
    mov eax, STATE_D07
    ret
.branch_5b:
    mov eax, STATE_D2D
    ret
.branch_61:
    mov eax, STATE_D48
    ret
.branch_67:
    mov eax, 0xffffffff
    jmp near FUNCTION_268E0
.branch_71:
    mov eax, 0xffffffff
    jmp near FUNCTION_27BC4
.branch_7b:
    mov eax, 0xffffffff
    jmp near FUNCTION_28D50
.branch_85:
    mov eax, STATE_D6D
    ret
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 8
    mov ebx, eax
    mov ecx, dword [edx*4 + STATE_EC7AC]
    mov esi, dword [eax + 0x7c]
    mov edx, dword [STATE_1F64]
    shl esi, 8
    add edx, esi
    mov ebp, dword [eax + 0x28]
    mov dword [esp], edx
    mov edx, dword [eax + 0x1c]
    mov esi, 0x100
    mov dword [esp + 4], edx
    mov edx, dword [eax + 0x2c]
.branch_bf:
    test esi, esi
    jle short .branch_116
    cmp edx, dword [ebx + 0x20]
    jb short .branch_e5
    mov eax, ebx
    mov dword [ebx + 0x2c], edx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je short .branch_116
    mov edx, dword [ebx + 0x1c]
    mov ebp, dword [ebx + 0x28]
    mov dword [esp + 4], edx
    mov edx, dword [ebx + 0x2c]
.branch_e5:
    mov edi, edx
    mov eax, dword [esp + 4]
    shr edi, 0x10
    add edi, eax
    mov eax, dword [esp]
    movzx edi, byte [edi]
    add edi, eax
    xor eax, eax
    mov al, byte [ecx]
    movsx edi, byte [edi]
    add edi, eax
    mov eax, dword [STATE_EEBF0]
    add edi, eax
    dec esi
    mov al, byte [edi + 0x380]
    add edx, ebp
    mov byte [ecx], al
    inc ecx
    jmp short .branch_bf
.branch_116:
    mov dword [ebx + 0x2c], edx
    add esp, 8
.branch_11c:
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov ebx, eax
    mov esi, dword [eax + 0x80]
    mov ecx, dword [STATE_1F64]
    shl esi, 8
    lea edi, [ecx + esi]
    mov esi, dword [eax + 0x84]
    shl esi, 8
    add ecx, esi
    mov ebp, 0x100
    mov dword [esp + 8], ecx
    mov ecx, dword [eax + 0x1c]
    mov edx, dword [edx*4 + STATE_EC7AC]
    mov dword [esp + 0x10], ecx
    mov ecx, dword [eax + 0x28]
    mov dword [esp + 4], edi
    mov dword [esp + 0xc], ecx
    mov ecx, dword [eax + 0x2c]
.branch_16e:
    test ebp, ebp
    jle near .branch_1ff
    cmp ecx, dword [ebx + 0x20]
    jb short .branch_19c
    mov eax, ebx
    mov dword [ebx + 0x2c], ecx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je short .branch_1ff
    mov ecx, dword [ebx + 0x1c]
    mov dword [esp + 0x10], ecx
    mov ecx, dword [ebx + 0x28]
    mov dword [esp + 0xc], ecx
    mov ecx, dword [ebx + 0x2c]
.branch_19c:
    mov esi, ecx
    mov eax, dword [esp + 0x10]
    shr esi, 0x10
    add esi, eax
    mov eax, dword [esp + 4]
    movzx edi, byte [esi]
    add edi, eax
    movsx edi, byte [edi]
    mov dword [esp], edi
    mov eax, dword [esp]
    movzx edi, byte [edx]
    add edi, eax
    mov eax, dword [STATE_EEBF0]
    add edi, eax
    mov dword [esp], eax
    mov al, byte [edi + 0x380]
    mov byte [edx], al
    mov edi, dword [esp + 8]
    movzx esi, byte [esi]
    add esi, edi
    movsx esi, byte [esi]
    movzx edi, byte [edx + 1]
    mov eax, dword [esp]
    add edi, esi
    dec ebp
    add edi, eax
    add edx, 2
    mov esi, dword [esp + 0xc]
    mov al, byte [edi + 0x380]
    add ecx, esi
    mov byte [edx - 1], al
    jmp near .branch_16e
.branch_1ff:
    mov dword [ebx + 0x2c], ecx
    add esp, 0x14
    jmp near .branch_11c
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov ebx, eax
    mov esi, 0x100
    mov ecx, edx
    mov eax, dword [eax + 0x7c]
    mov ebp, dword [ebx + 0x28]
    mov edx, dword [STATE_1F68]
    shl ecx, 2
    shl eax, 9
    mov ecx, dword [ecx + STATE_EC7AC]
    add edx, eax
    mov eax, dword [ebx + 0x1c]
    mov dword [esp + 4], edx
    mov dword [esp + 8], eax
    mov edx, dword [ebx + 0x2c]
.branch_243:
    test esi, esi
    jle short .branch_2b7
    cmp edx, dword [ebx + 0x20]
    jb short .branch_269
    mov eax, ebx
    mov dword [ebx + 0x2c], edx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je short .branch_2b7
    mov eax, dword [ebx + 0x1c]
    mov ebp, dword [ebx + 0x28]
    mov edx, dword [ebx + 0x2c]
    mov dword [esp + 8], eax
.branch_269:
    mov eax, edx
    mov edi, dword [esp + 8]
    shr eax, 0x10
    add eax, edi
    mov al, byte [eax]
    and eax, strict dword 0xff
    mov edi, dword [esp + 4]
    add eax, eax
    add eax, edi
    xor edi, edi
    mov di, word [ecx]
    add edi, strict dword 0xffff8000
    movsx eax, word [eax]
    sar edi, 4
    add eax, edi
    add eax, eax
    mov dword [esp], eax
    mov edi, dword [esp]
    mov eax, dword [STATE_EEBEC]
    add eax, edi
    dec esi
    mov ax, word [eax + 0x8000]
    add edx, ebp
    mov word [ecx], ax
    add ecx, 2
    jmp short .branch_243
.branch_2b7:
    mov dword [ebx + 0x2c], edx
    add esp, 0xc
    jmp near .branch_11c
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 8
    mov ebx, eax
    mov esi, 0x100
    mov ecx, edx
    mov eax, dword [eax + 0x7c]
    mov ebp, dword [ebx + 0x1c]
    mov edx, dword [STATE_1F68]
    shl ecx, 2
    shl eax, 9
    mov ecx, dword [ecx + STATE_EC7AC]
    add edx, eax
    mov eax, dword [ebx + 0x28]
    mov dword [esp], edx
    mov dword [esp + 4], eax
    mov edx, dword [ebx + 0x2c]
.branch_2fa:
    test esi, esi
    jle near .branch_116
    cmp edx, dword [ebx + 0x20]
    jb short .branch_328
    mov eax, ebx
    mov dword [ebx + 0x2c], edx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je near .branch_116
    mov ebp, dword [ebx + 0x1c]
    mov eax, dword [ebx + 0x28]
    mov edx, dword [ebx + 0x2c]
    mov dword [esp + 4], eax
.branch_328:
    mov eax, edx
    shr eax, 0x10
    mov al, byte [eax + ebp]
    and eax, strict dword 0xff
    mov edi, dword [esp]
    add eax, eax
    add eax, edi
    movsx edi, word [ecx]
    sar edi, 4
    movsx eax, word [eax]
    add eax, edi
    mov edi, dword [STATE_EEBEC]
    add eax, eax
    add eax, edi
    dec esi
    mov ax, word [eax + 0x8000]
    mov word [ecx], ax
    mov eax, dword [esp + 4]
    add ecx, 2
    add edx, eax
    jmp short .branch_2fa
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x1c
    mov ebx, eax
    mov ecx, dword [eax + 0x80]
    mov eax, dword [STATE_1F68]
    shl ecx, 9
    lea esi, [eax + ecx]
    mov ecx, dword [ebx + 0x84]
    mov edx, dword [edx*4 + STATE_EC7AC]
    shl ecx, 9
    mov dword [ebp - 0x24], esi
    add eax, ecx
    mov esi, 0x100
    mov dword [ebp - 0x20], eax
    mov eax, dword [ebx + 0x1c]
    mov dword [ebp - 0x14], esi
    mov dword [ebp - 0x18], eax
    mov eax, dword [ebx + 0x28]
    mov ecx, dword [ebx + 0x2c]
    mov dword [ebp - 0x1c], eax
.branch_3b3:
    cmp dword [ebp - 0x14], 0
    jle near .branch_471
    cmp ecx, dword [ebx + 0x20]
    jb short .branch_3e5
    mov eax, ebx
    mov dword [ebx + 0x2c], ecx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je near .branch_471
    mov eax, dword [ebx + 0x1c]
    mov dword [ebp - 0x18], eax
    mov eax, dword [ebx + 0x28]
    mov ecx, dword [ebx + 0x2c]
    mov dword [ebp - 0x1c], eax
.branch_3e5:
    mov eax, ecx
    mov edi, dword [ebp - 0x18]
    shr eax, 0x10
    add eax, edi
    movzx esi, byte [eax]
    mov edi, dword [ebp - 0x24]
    add esi, esi
    add esi, edi
    movsx esi, word [esi]
    mov dword [ebp - 0x28], esi
    xor esi, esi
    mov si, word [edx]
    add esi, strict dword 0xffff8000
    mov edi, dword [ebp - 0x28]
    sar esi, 4
    add edi, esi
    mov dword [ebp - 0x2c], edi
    lea esi, [edi + edi]
    mov edi, dword [STATE_EEBEC]
    add esi, edi
    mov si, word [esi + 0x8000]
    mov word [edx], si
    mov al, byte [eax]
    and eax, strict dword 0xff
    mov esi, dword [ebp - 0x20]
    add eax, eax
    add eax, esi
    movsx esi, word [eax]
    xor eax, eax
    mov ax, word [edx + 2]
    add eax, strict dword 0xffff8000
    sar eax, 4
    add eax, esi
    mov dword [ebp - 0x2c], eax
    add eax, eax
    add eax, edi
    add edx, 4
    mov esi, dword [ebp - 0x14]
    mov ax, word [eax + 0x8000]
    dec esi
    mov word [edx - 2], ax
    mov eax, dword [ebp - 0x1c]
    mov dword [ebp - 0x14], esi
    add ecx, eax
    jmp near .branch_3b3
.branch_471:
    mov dword [ebx + 0x2c], ecx
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x1c
    mov ebx, eax
    mov ecx, dword [eax + 0x80]
    mov eax, dword [STATE_1F68]
    shl ecx, 9
    lea esi, [eax + ecx]
    mov ecx, dword [ebx + 0x84]
    mov edx, dword [edx*4 + STATE_EC7AC]
    shl ecx, 9
    mov dword [ebp - 0x24], esi
    add eax, ecx
    mov esi, 0x100
    mov dword [ebp - 0x20], eax
    mov eax, dword [ebx + 0x1c]
    mov dword [ebp - 0x14], esi
    mov dword [ebp - 0x18], eax
    mov eax, dword [ebx + 0x28]
    mov ecx, dword [ebx + 0x2c]
    mov dword [ebp - 0x1c], eax
.branch_4c9:
    cmp dword [ebp - 0x14], 0
    jle short .branch_471
    cmp ecx, dword [ebx + 0x20]
    jb short .branch_4f3
    mov eax, ebx
    mov dword [ebx + 0x2c], ecx
    call FUNCTION_29EE5
    cmp dword [ebx + 0x30], 0
    je short .branch_471
    mov eax, dword [ebx + 0x1c]
    mov dword [ebp - 0x18], eax
    mov eax, dword [ebx + 0x28]
    mov ecx, dword [ebx + 0x2c]
    mov dword [ebp - 0x1c], eax
.branch_4f3:
    mov eax, ecx
    mov edi, dword [ebp - 0x18]
    shr eax, 0x10
    add eax, edi
    movzx esi, byte [eax]
    mov edi, dword [ebp - 0x24]
    add esi, esi
    add esi, edi
    movsx esi, word [esi]
    mov dword [ebp - 0x28], esi
    movsx esi, word [edx]
    mov edi, dword [ebp - 0x28]
    sar esi, 4
    add edi, esi
    mov dword [ebp - 0x2c], edi
    lea esi, [edi + edi]
    mov edi, dword [STATE_EEC00]
    add esi, edi
    mov si, word [esi + 0x8000]
    mov word [edx], si
    mov al, byte [eax]
    and eax, strict dword 0xff
    mov esi, dword [ebp - 0x20]
    add eax, eax
    add eax, esi
    mov esi, dword [edx]
    sar esi, 0x10
    movsx eax, word [eax]
    sar esi, 4
    add esi, eax
    lea eax, [esi + esi]
    add edx, 4
    add eax, edi
    mov dword [ebp - 0x2c], esi
    mov esi, dword [ebp - 0x14]
    mov ax, word [eax + 0x8000]
    dec esi
    mov word [edx - 2], ax
    mov eax, dword [ebp - 0x1c]
    mov dword [ebp - 0x14], esi
    add ecx, eax
    jmp near .branch_4c9
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
