bits 32

; Audio/library operation at retail campaign 0x28820; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_28820:
; 5 symbolic dispatch code pointers
    dd CODE_BASE + .branch_24
    dd CODE_BASE + .branch_24
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_3f
    dd CODE_BASE + .branch_45
.branch_14:
    add eax, 2
    cmp eax, 4
    ja short .branch_4b
    jmp dword cs:[eax*4 + CODE_28820]
.branch_24:
    mov eax, dword [STATE_1F3C]
    add eax, 2
    cmp eax, 4
    ja short .branch_4b
    jmp dword cs:[eax*4 + CODE_28820]
.branch_39:
    mov eax, STATE_BB4
    ret
.branch_3f:
    mov eax, STATE_BC4
    ret
.branch_45:
    mov eax, STATE_BEC
    ret
.branch_4b:
    mov eax, STATE_C14
    ret
    lea eax, [byte eax + 0]
.branch_54:
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov dword [esp], eax
    mov ecx, edx
    pushfd
    pop eax
    cli
    mov ebx, 0x388
    mov esi, eax
    mov al, byte [esp]
    mov edx, ebx
    out dx, al
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    mov edx, 0x389
    mov al, cl
    out dx, al
    mov ecx, 0x23
.branch_8e:
    mov edx, ebx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub ecx, 7
    jne short .branch_8e
    mov eax, esi
    push eax
    popfd
    add esp, 4
    pop esi
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_b8:
    push ebx
    push ecx
    push edx
    cmp eax, dword [STATE_1F34]
    jne short .branch_cc
    cmp dword [STATE_1F20], 0
    jne short .branch_e0
.branch_cc:
    mov edx, 2
    mov eax, 0xfffffffe
    mov dword [STATE_1F3C], edx
    pop edx
    pop ecx
    pop ebx
    ret
.branch_e0:
    pushfd
    pop eax
    cli
    mov ebx, eax
    xor edx, edx
    mov eax, 0xb0
    xor ecx, ecx
    call .branch_54
    mov dword [STATE_1F20], ecx
    mov dword [STATE_1F24], ecx
    mov dword [STATE_EC780], ecx
    mov eax, ebx
    mov dword [STATE_EC78C], ecx
    push eax
    popfd
    cmp dword [STATE_1F28], 0
    je short .branch_123
    mov eax, dword [STATE_EC77C]
    call dword [STATE_1F28]
.branch_123:
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push edx
    mov edx, dword [STATE_1F24]
    test edx, edx
    je short .branch_183
    mov eax, edx
    inc eax
    xor edx, edx
    mov dl, byte [eax - 1]
    mov dword [STATE_1F24], eax
    test edx, edx
    je short .branch_160
    mov eax, 0xa0
    call .branch_54
    mov eax, 0xb0
    mov edx, dword [STATE_EC784]
    jmp short .branch_165
.branch_160:
    mov eax, 0xb0
.branch_165:
    call .branch_54
    mov ebx, dword [STATE_EC780]
    dec ebx
    mov dword [STATE_EC780], ebx
    jne short .branch_183
    mov eax, dword [STATE_1F34]
    call .branch_b8
.branch_183:
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_188:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebx, eax
    pushfd
    pop eax
    cli
    mov esi, dword [STATE_1F34]
    mov ecx, eax
    cmp ebx, esi
    jne short .branch_1a7
    cmp dword [STATE_1F20], 0
    jne short .branch_1bf
.branch_1a7:
    mov eax, ecx
    push eax
    popfd
    mov dword [STATE_1F3C], 2
    mov eax, 0xfffffffe
    jmp near .branch_240
.branch_1bf:
    cmp edx, strict dword 0xff
    jl short .branch_1cc
    mov edx, 0xff
.branch_1cc:
    test edx, edx
    jg short .branch_1d2
    xor edx, edx
.branch_1d2:
    mov ebp, dword [STATE_1F2C]
    mov dword [STATE_EC788], edx
    imul edx, ebp
    mov ebx, 0xff
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov esi, dword [STATE_1F20]
    mov edx, eax
    mov al, byte [esi + 9]
    xor ebx, ebx
    and al, 0x3f
    mov bl, al
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    xor bl, 0x3f
    add eax, strict dword 0x80
    imul ebx, eax
    mov edi, 0xff
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv edi
    mov ebx, eax
    mov al, byte [esi + 9]
    xor bl, 0x3f
    and al, 0xc0
    mov edx, ebx
    and eax, edi
    or edx, eax
    mov eax, 0x43
    call .branch_54
    mov eax, ecx
    push eax
    popfd
    xor eax, eax
.branch_240:
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push edx
    test eax, eax
    jg short .branch_24f
    xor eax, eax
.branch_24f:
    cmp eax, strict dword 0xff
    jl short .branch_25b
    mov eax, 0xff
.branch_25b:
    mov edx, dword [STATE_EC788]
    mov dword [STATE_1F2C], eax
    mov eax, dword [STATE_1F34]
    call .branch_188
    xor eax, eax
    pop edx
    ret
    mov eax, dword [STATE_1F2C]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push esi
    push edi
    push ebp
    mov esi, eax
    mov edi, ecx
    cmp ebx, dword [STATE_EC78C]
    jge short .branch_29f
    mov ebp, 1
    mov eax, 0xfffffffe
    mov dword [STATE_1F3C], ebp
    pop ebp
    pop edi
    pop esi
    ret
.branch_29f:
    mov eax, dword [STATE_1F34]
    call .branch_b8
    mov ebp, dword [STATE_1F34]
    inc ebp
    mov dword [STATE_1F34], ebp
    cmp ebp, 1
    jge short .branch_2c5
    mov dword [STATE_1F34], 1
.branch_2c5:
    pushfd
    pop eax
    cli
    mov ecx, eax
    mov eax, dword [esi]
    mov dword [STATE_EC78C], ebx
    mov dword [STATE_EC780], eax
    lea eax, [esi + 0x17]
    mov dword [STATE_1F20], esi
    mov dword [STATE_1F24], eax
    mov al, byte [esi + 0x16]
    mov dword [STATE_EC77C], edi
    and al, 7
    and eax, strict dword 0xff
    shl eax, 2
    or al, 0x20
    mov dword [STATE_EC784], eax
    cmp edx, strict dword 0xff
    jl short .branch_30c
    mov edx, 0xff
.branch_30c:
    test edx, edx
    jg short .branch_312
    xor edx, edx
.branch_312:
    mov edi, dword [STATE_1F2C]
    mov dword [STATE_EC788], edx
    imul edx, edi
    mov ebx, 0xff
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    mov al, byte [esi + 9]
    xor ebx, ebx
    and al, 0x3f
    mov bl, al
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    xor bl, 0x3f
    add eax, strict dword 0x80
    imul ebx, eax
    mov edi, 0xff
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv edi
    mov ebx, eax
    mov al, byte [esi + 9]
    xor bl, 0x3f
    and al, 0xc0
    xor edx, edx
    and eax, edi
    mov dl, byte [esi + 6]
    or ebx, eax
    mov eax, 0x20
    call .branch_54
    xor edx, edx
    mov eax, 0x40
    mov dl, byte [esi + 8]
    call .branch_54
    xor edx, edx
    mov eax, 0x60
    mov dl, byte [esi + 0xa]
    call .branch_54
    xor edx, edx
    mov eax, 0x80
    mov dl, byte [esi + 0xc]
    call .branch_54
    xor edx, edx
    mov eax, 0xe0
    mov dl, byte [esi + 0xe]
    call .branch_54
    xor edx, edx
    mov eax, 0x23
    mov dl, byte [esi + 7]
    call .branch_54
    mov eax, 0x43
    mov edx, ebx
    call .branch_54
    xor edx, edx
    mov eax, 0x63
    mov dl, byte [esi + 0xb]
    call .branch_54
    xor edx, edx
    mov eax, 0x83
    mov dl, byte [esi + 0xd]
    call .branch_54
    xor edx, edx
    mov eax, 0xe3
    mov dl, byte [esi + 0xf]
    call .branch_54
    mov eax, 0xc0
    xor edx, edx
    call .branch_54
    mov eax, ecx
    push eax
    popfd
    mov eax, dword [STATE_1F34]
    pop ebp
    pop edi
    pop esi
    ret
    push ebx
    push edx
    mov edx, eax
    mov ebx, dword [STATE_1F34]
    xor eax, eax
    cmp edx, ebx
    jne short .branch_432
    cmp dword [STATE_EC780], 0
    jle short .branch_432
    mov eax, 1
.branch_432:
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    mov dword [STATE_1F28], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    push edi
    push ebp
    mov edx, dword [STATE_1F38]
    test edx, edx
    je short .branch_482
    je short .branch_47a
    mov eax, dword [STATE_1F34]
    call .branch_b8
    mov eax, dword [STATE_1F30]
    xor ecx, ecx
    call FUNCTION_24E4E
    xor eax, eax
    mov dword [STATE_1F30], ecx
    call FUNCTION_2CB64
    mov dword [STATE_1F38], ecx
.branch_47a:
    xor edi, edi
    mov dword [STATE_1F3C], edi
.branch_482:
    mov edx, 0x8c
    xor eax, eax
    mov ebx, 2
    call FUNCTION_2CAC4
    mov eax, dword [STATE_1F34]
    xor ecx, ecx
    call .branch_b8
    mov eax, CODE_2894C
    mov ebp, 1
    call FUNCTION_24D4B
    mov dword [STATE_1F30], eax
    call FUNCTION_24EB2
    xor eax, eax
    mov dword [STATE_1F38], ebp
    mov dword [STATE_1F28], eax
    mov dword [STATE_1F3C], eax
    pop ebp
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push esi
    cmp dword [STATE_1F38], 0
    je short .branch_504
    mov eax, dword [STATE_1F34]
    call .branch_b8
    mov eax, dword [STATE_1F30]
    xor ebx, ebx
    call FUNCTION_24E4E
    xor eax, eax
    mov dword [STATE_1F30], ebx
    call FUNCTION_2CB64
    mov dword [STATE_1F38], ebx
.branch_504:
    xor esi, esi
    xor eax, eax
    mov dword [STATE_1F3C], esi
    pop esi
    pop ebx
    ret
