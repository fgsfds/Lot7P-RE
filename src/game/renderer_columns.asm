bits 32

; Renderer column loops and write variants, preserving self-modification slots and NOP alignment.
renderer_columns:
.branch_0:
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    shr ebx, 0x20
    add edx, strict dword 0x88888888
    mov bl, byte [esi + ebx]
    add edi, strict dword 0x140
    mov al, byte [ebx - 0x77777778]
    dec ch
    mov byte [edi - 0x140], al
    jne short .branch_0
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    ret
    push ebp
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    inc ch
    mov dword [CODE_3C0EA], ebx
    jmp short .branch_34
.branch_34:
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    shr ebx, cl
    mov bl, byte [esi + ebx]
    cmp bl, 0xff
    je short .branch_48
    mov al, byte [ebx - 0x77777778]
    mov byte [edi], al
.branch_48:
    db 0x3, 0xd5 ; add edx, ebp (load-form encoding)
    add edi, strict dword 0x140
    dec ch
    jne short .branch_34
    pop ebp
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    ret
    mov dword [CODE_3C12B], eax
    ret
    push ebp
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    db 0x33, 0xc0 ; xor eax, eax (load-form encoding)
    inc ch
    mov dword [CODE_3C123], ebx
    jmp short .branch_6d
.branch_6d:
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    shr ebx, cl
    mov bl, byte [esi + ebx]
    cmp bl, 0xff
    je short .branch_89
    mov al, byte [ebx - 0x77777778]
    mov ah, byte [edi]
    mov al, byte [eax - 0x77777778]
    mov byte [edi], al
.branch_89:
    db 0x3, 0xd5 ; add edx, ebp (load-form encoding)
    add edi, strict dword 0x140
    dec ch
    jne short .branch_6d
    pop ebp
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    ret
    push ebp
    mov byte [CODE_3C1FC], cl
    mov byte [CODE_3C1E5], cl
    mov byte [CODE_3C233], cl
    mov byte [CODE_3C219], cl
    mov ebp, dword [edx]
    mov dword [CODE_3C23C], ebp
    mov ebp, dword [edx + 4]
    mov dword [CODE_3C21F], ebp
    mov ebp, dword [edx + 8]
    mov dword [CODE_3C205], ebp
    mov ebp, dword [edx + 0xc]
    mov dword [CODE_3C1EE], ebp
    mov ebp, dword [esi]
    mov dword [CODE_3C244], ebp
    mov ebp, dword [esi + 4]
    mov dword [CODE_3C22B], ebp
    mov ebp, dword [esi + 8]
    mov dword [CODE_3C211], ebp
    mov ebp, dword [esi + 0xc]
    mov dword [CODE_3C1F4], ebp
    mov ebp, dword [ebx]
    mov dword [CODE_3C236], ebp
    mov ebp, dword [ebx + 4]
    mov dword [CODE_3C225], ebp
    mov ebp, dword [ebx + 8]
    mov dword [CODE_3C1FF], ebp
    mov ebp, dword [ebx + 0xc]
    and ebp, strict dword 0xffffff00
    mov dword [CODE_3C1E8], ebp
    db 0x8a, 0xdd ; mov bl, ch (load-form encoding)
    mov dword [STATE_EAF80], eax
    mov edx, dword [eax]
    mov esi, dword [eax + 4]
    mov ebp, dword [eax + 8]
    mov ecx, dword [eax + 0xc]
    db 0x8a, 0xcb ; mov cl, bl (load-form encoding)
    inc cl
    jmp short .branch_139
.branch_139:
    db 0x8b, 0xc1 ; mov eax, ecx (load-form encoding)
    shr eax, 0x20
    add ecx, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    mov bh, byte [eax - 0x77777778]
    db 0x8b, 0xc5 ; mov eax, ebp (load-form encoding)
    shr eax, 0x20
    add ebp, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    add edi, strict dword 0x140
    mov bl, byte [eax - 0x77777778]
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x20
    shl ebx, 0x10
    mov al, byte [eax - 0x77777778]
    add esi, strict dword 0x88888888
    mov bh, byte [eax - 0x77777778]
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    shr eax, 0x20
    add edx, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    dec cl
    mov bl, byte [eax - 0x77777778]
    mov dword [edi - 0x140], ebx
    jne short .branch_139
    mov eax, dword [STATE_EAF80]
    mov dword [eax], edx
    mov dword [eax + 4], esi
    mov dword [eax + 8], ebp
    mov dword [eax + 0xc], ecx
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    pop ebp
    ret
    push ebp
    mov byte [CODE_3C364], cl
    mov byte [CODE_3C346], cl
    mov byte [CODE_3C32B], cl
    mov byte [CODE_3C310], cl
    mov ebp, dword [edx]
    mov dword [CODE_3C36D], ebp
    mov ebp, dword [edx + 4]
    mov dword [CODE_3C34C], ebp
    mov ebp, dword [edx + 8]
    mov dword [CODE_3C334], ebp
    mov ebp, dword [edx + 0xc]
    mov dword [CODE_3C319], ebp
    mov ebp, dword [esi]
    mov dword [CODE_3C377], ebp
    mov ebp, dword [esi + 4]
    mov dword [CODE_3C35C], ebp
    mov ebp, dword [esi + 8]
    mov dword [CODE_3C33E], ebp
    mov ebp, dword [esi + 0xc]
    mov dword [CODE_3C323], ebp
    mov ebp, dword [ebx]
    and ebp, strict dword 0xffffff00
    mov dword [CODE_3C367], ebp
    mov ebp, dword [ebx + 4]
    mov dword [CODE_3C356], ebp
    mov ebp, dword [ebx + 8]
    mov dword [CODE_3C32E], ebp
    mov ebp, dword [ebx + 0xc]
    and ebp, strict dword 0xffffff00
    mov dword [CODE_3C313], ebp
    db 0x8a, 0xdd ; mov bl, ch (load-form encoding)
    mov dword [STATE_EAF80], eax
    mov edx, dword [eax]
    mov esi, dword [eax + 4]
    mov ebp, dword [eax + 8]
    mov ecx, dword [eax + 0xc]
    db 0x8a, 0xcb ; mov cl, bl (load-form encoding)
    inc cl
    jmp short .branch_262
.branch_262:
    db 0x32, 0xd2 ; xor dl, dl (load-form encoding)
    db 0x8b, 0xc1 ; mov eax, ecx (load-form encoding)
    shr eax, 0x20
    add ecx, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    cmp al, 0xff
    db 0x12, 0xd2 ; adc dl, dl (load-form encoding)
    mov bh, byte [eax - 0x77777778]
    db 0x8b, 0xc5 ; mov eax, ebp (load-form encoding)
    shr eax, 0x20
    add ebp, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    cmp al, 0xff
    db 0x12, 0xd2 ; adc dl, dl (load-form encoding)
    mov bl, byte [eax - 0x77777778]
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x20
    shl ebx, 0x10
    mov al, byte [eax - 0x77777778]
    cmp al, 0xff
    db 0x12, 0xd2 ; adc dl, dl (load-form encoding)
    add esi, strict dword 0x88888888
    mov bh, byte [eax - 0x77777778]
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    shr eax, 0x20
    add edx, strict dword 0x88888888
    mov al, byte [eax - 0x77777778]
    cmp al, 0xff
    db 0x12, 0xd2 ; adc dl, dl (load-form encoding)
    mov bl, byte [eax - 0x77777778]
    add edi, strict dword 0x140
    db 0x8a, 0xc2 ; mov al, dl (load-form encoding)
    shl eax, 5
    add eax, strict dword CODE_3C3A1
    jmp eax
.branch_2e5:
    mov eax, dword [STATE_EAF80]
    mov dword [eax], edx
    mov dword [eax + 4], esi
    mov dword [eax + 8], ebp
    mov dword [eax + 0xc], ecx
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    pop ebp
    ret
    dec cl
    jne near .branch_262
    jmp short .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov byte [edi - 0x140], bl
    dec cl
    jne near .branch_262
    jmp short .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov byte [edi - 0x13f], bh
    dec cl
    jne near .branch_262
    jmp short .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov word [edi - 0x140], bx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    shr ebx, 0x10
    mov byte [edi - 0x13e], bl
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov byte [edi - 0x140], bl
    shr ebx, 0x10
    mov byte [edi - 0x13e], bl
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    shr ebx, 8
    mov word [edi - 0x13f], bx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov word [edi - 0x140], bx
    shr ebx, 0x10
    mov byte [edi - 0x13e], bl
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    shr ebx, 0x10
    mov byte [edi - 0x13d], bh
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov byte [edi - 0x140], bl
    shr ebx, 0x10
    mov byte [edi - 0x13d], bh
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    mov byte [edi - 0x13f], bh
    shr ebx, 0x10
    mov byte [edi - 0x13d], bh
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    mov word [edi - 0x140], bx
    shr ebx, 0x10
    mov byte [edi - 0x13d], bh
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    shr ebx, 0x10
    mov word [edi - 0x13e], bx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    mov byte [edi - 0x140], bl
    shr ebx, 0x10
    mov word [edi - 0x13e], bx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    mov byte [edi - 0x13f], bh
    shr ebx, 0x10
    mov word [edi - 0x13e], bx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
    nop
    nop
    nop
    mov dword [edi - 0x140], ebx
    dec cl
    jne near .branch_262
    jmp near .branch_2e5
