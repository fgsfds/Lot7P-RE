bits 32

; Renderer span entry with rotating write mask, saved positions, and patched operands.
renderer_span_3bd6c:
.branch_0:
    push ebp
    db 0x8a, 0xc8 ; mov cl, al (load-form encoding)
    mov al, 0x11
    rol al, cl
    mov byte [CODE_3BD6B], al
    cmp dword [STATE_EAF84], 4
    jge short .branch_1b
    db 0x8a, 0xcc ; mov cl, ah (load-form encoding)
    mov al, 0x11
    rol al, cl
.branch_1b:
    mov byte [CODE_3BF55], al
    and ecx, strict dword 0xff00
    mov dword [CODE_3BD57], esi
    mov dword [CODE_3BD5B], ebx
    mov dword [CODE_3BD5F], edi
    mov eax, dword [STATE_EAF7C]
    shl eax, 2
    mov dword [CODE_3BD63], eax
    mov dword [CODE_3BE9A], eax
    mov dword [CODE_3BEB3], eax
    mov dword [CODE_3BED2], eax
    mov dword [CODE_3BEF4], eax
    mov eax, dword [STATE_EAF80]
    shl eax, 2
    and eax, strict dword 0xffffff00
    mov dword [CODE_3BD67], eax
    mov dword [CODE_3BEA7], eax
    mov dword [CODE_3BEC6], eax
    mov dword [CODE_3BEE8], eax
    mov dword [CODE_3BF0D], eax
    mov edx, 0x3c4
    mov al, 2
    out dx, al
.branch_87:
    mov edx, 0x3c5
    mov al, byte [CODE_3BD6B]
    out dx, al
    mov esi, dword [CODE_3BD57]
    mov edx, dword [CODE_3BD5B]
    mov edi, dword [CODE_3BD5F]
    mov eax, dword [STATE_EAF84]
    shr eax, 2
    inc al
    db 0x8a, 0xd0 ; mov dl, al (load-form encoding)
    shr dl, 1
    jae short .branch_d8
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    add esi, dword [CODE_3BD63]
    mov cl, byte [eax - 0x77777778]
    add edx, dword [CODE_3BD67]
    mov bl, byte [ecx - 0x77777778]
    mov byte [edi], bl
    inc edi
.branch_d8:
    shr dl, 1
    jae short .branch_124
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    add esi, dword [CODE_3BD63]
    mov cl, byte [eax - 0x77777778]
    add edx, dword [CODE_3BD67]
    mov bl, byte [ecx - 0x77777778]
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    add esi, dword [CODE_3BD63]
    mov cl, byte [eax - 0x77777778]
    add edx, dword [CODE_3BD67]
    mov bh, byte [ecx - 0x77777778]
    mov word [edi], bx
    add edi, 2
.branch_124:
    test dl, dl
    je near .branch_1bb
.branch_12c:
    lea eax, [esi - 0x77777778]
    shr esi, 0x1a
    shld esi, edx, 6
    add edx, strict dword 0x88888888
    mov cl, byte [esi - 0x77777778]
    lea esi, [eax - 0x77777778]
    mov bl, byte [ecx - 0x77777778]
    shr eax, 0x1a
    shld eax, edx, 6
    add edx, strict dword 0x88888888
    mov cl, byte [eax - 0x77777778]
    lea eax, [esi - 0x77777778]
    mov bh, byte [ecx - 0x77777778]
    shl ebx, 0x10
    shr esi, 0x1a
    shld esi, edx, 6
    add edx, strict dword 0x88888888
    mov cl, byte [esi - 0x77777778]
    lea esi, [eax - 0x77777778]
    mov bl, byte [ecx - 0x77777778]
    shr eax, 0x1a
    shld eax, edx, 6
    mov cl, byte [eax - 0x77777778]
    add edx, strict dword 0x88888888
    mov bh, byte [ecx - 0x77777778]
    rol ebx, 0x10
    mov dword [edi], ebx
    add edi, 4
    dec dl
    jne near .branch_12c
.branch_1bb:
    mov eax, dword [STATE_EAF7C]
    add dword [CODE_3BD57], eax
    mov eax, dword [STATE_EAF80]
    add dword [CODE_3BD5B], eax
    dec dword [STATE_EAF84]
    mov al, byte [CODE_3BD6B]
    rol al, 1
    cmp al, 0x11
    jne short .branch_1e8
    inc dword [CODE_3BD5F]
.branch_1e8:
    cmp al, 0x88
    mov byte [CODE_3BD6B], al
    jne near .branch_87
    pop ebp
    ret
