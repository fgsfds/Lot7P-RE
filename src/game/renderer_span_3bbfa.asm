bits 32

; Renderer span entry and unrolled pixel writes; preserve all writable instruction operands.
renderer_span_3bbfa:
.branch_0:
    push ebp
    mov eax, dword [STATE_EAF7C]
    mov dword [CODE_3BCC7], eax
    mov dword [CODE_3BCE0], eax
    mov dword [CODE_3BCFF], eax
    mov dword [CODE_3BD21], eax
    and edx, strict dword 0xffffff00
    and dword [STATE_EAF80], strict dword 0xffffff00
    mov eax, dword [STATE_EAF80]
    mov dword [CODE_3BCD4], eax
    mov dword [CODE_3BCF3], eax
    mov dword [CODE_3BD15], eax
    mov dword [CODE_3BD3D], eax
    db 0x86, 0xcd ; xchg ch, cl (load-form encoding)
    shr dword [STATE_EAF84], 1
    mov dl, byte [STATE_EAF84]
    jae short .branch_77
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    mov cl, byte [eax - 0x77777778]
    mov bl, byte [ecx - 0x77777778]
    add esi, dword [STATE_EAF7C]
    add edx, dword [STATE_EAF80]
    mov byte [edi], bl
    inc edi
.branch_77:
    shr dl, 1
    jae short .branch_c3
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    mov cl, byte [eax - 0x77777778]
    mov bl, byte [ecx - 0x77777778]
    add esi, dword [STATE_EAF7C]
    add edx, dword [STATE_EAF80]
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    shr eax, 0x1a
    shld eax, edx, 6
    mov cl, byte [eax - 0x77777778]
    mov bh, byte [ecx - 0x77777778]
    add esi, dword [STATE_EAF7C]
    add edx, dword [STATE_EAF80]
    mov word [edi], bx
    add edi, 2
.branch_c3:
    test dl, dl
    je near .branch_15b
.branch_cb:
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
    add edi, 4
    mov cl, byte [eax - 0x77777778]
    add edx, strict dword 0x88888888
    mov bh, byte [ecx - 0x77777778]
    rol ebx, 0x10
    dec dl
    mov dword [edi - 4], ebx
    jne near .branch_cb
.branch_15b:
    pop ebp
    ret
