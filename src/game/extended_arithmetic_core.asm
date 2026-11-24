bits 32

; Extended-precision arithmetic and conversion helpers; retain shared entries, partial registers, flags, and stack contracts.
extended_arithmetic_core:
.branch_0:
    push esi
    push ecx
    push ebx
    mov si, word [edx + 8]
    xor si, 0x8000
    jmp short .branch_15
    push esi
    push ecx
    push ebx
    mov si, word [edx + 8]
.branch_15:
    mov ecx, dword [edx + 4]
    mov ebx, dword [edx]
    shl esi, 0x10
    mov si, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_68
    pop ebx
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    mov word [ebx + 8], si
    pop ecx
    pop esi
    ret
    push esi
    push ecx
    push ebx
    mov si, word [esp + 0x18]
    mov ecx, dword [esp + 0x14]
    mov ebx, dword [esp + 0x10]
    shl esi, 0x10
    mov si, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_68
    pop ebx
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    mov word [ebx + 8], si
    pop ecx
    pop esi
    ret 0xc
.branch_68:
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_8b
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_8b
    db 0x66, 0x3, 0xf6 ; add si, si (load-form encoding)
    jne short .branch_88
    shr esi, 0x10
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    db 0x66, 0xb, 0xde ; or bx, si (load-form encoding)
    db 0xb, 0xda ; or ebx, edx (load-form encoding)
    je short .branch_87
    shr esi, 1
.branch_87:
    ret
.branch_88:
    rcr si, 1
.branch_8b:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne short .branch_9c
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    jne short .branch_9c
    test esi, 0x7fff0000
    jne short .branch_9c
    ret
.branch_9c:
    push ebp
    push edi
    db 0x87, 0xce ; xchg esi, ecx (load-form encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    rol edi, 0x10
    sar edi, 0x10
    sar ecx, 0x10
    and edi, strict dword 0x80007fff
    and ecx, strict dword 0x80007fff
    db 0x8b, 0xe9 ; mov ebp, ecx (load-form encoding)
    rol edi, 0x10
    rol ecx, 0x10
    db 0x66, 0x3, 0xcf ; add cx, di (load-form encoding)
    rol edi, 0x10
    rol ecx, 0x10
    db 0x66, 0x2b, 0xcf ; sub cx, di (load-form encoding)
    je short .branch_eb
    jae short .branch_d7
    db 0x8b, 0xef ; mov ebp, edi (load-form encoding)
    neg cx
    xchg ebx, eax
    db 0x87, 0xd6 ; xchg esi, edx (load-form encoding)
.branch_d7:
    cmp cx, 0x40
    jbe short .branch_eb
    db 0x3, 0xed ; add ebp, ebp (load-form encoding)
    rcr bp, 1
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    db 0x8b, 0xd6 ; mov edx, esi (load-form encoding)
    db 0x8b, 0xf5 ; mov esi, ebp (load-form encoding)
    pop edi
    pop ebp
    ret
.branch_eb:
    mov ch, 0
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jns short .branch_100
    mov ch, 0xff
    neg esi
    neg ebx
    sbb esi, 0
    xor ebp, strict dword 0x80000000
.branch_100:
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
    cmp cl, 0
    je short .branch_133
    push ebx
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    cmp cl, 0x20
    jb short .branch_125
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    setne bl
    db 0x8b, 0xfb ; mov edi, ebx (load-form encoding)
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    cmp cl, 0x40
    jne short .branch_121
    db 0xb, 0xfa ; or edi, edx (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
.branch_121:
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
.branch_125:
    shrd ebx, eax, cl
    db 0xb, 0xfb ; or edi, ebx (load-form encoding)
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    shrd eax, edx, cl
    shrd edx, ebx, cl
    pop ebx
.branch_133:
    db 0x3, 0xc3 ; add eax, ebx (load-form encoding)
    db 0x13, 0xd6 ; adc edx, esi (load-form encoding)
    adc ch, 0
    jns short .branch_164
    cmp cl, 0x40
    jne short .branch_155
    test edi, 0x7fffffff
    setne bl
    shr ebx, 1
    adc eax, 0
    adc edx, 0
    adc ch, 0
.branch_155:
    neg edx
    neg eax
    sbb edx, 0
    mov ch, 0
    xor ebp, strict dword 0x80000000
.branch_164:
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    db 0xa, 0xdd ; or bl, ch (load-form encoding)
    db 0xb, 0xda ; or ebx, edx (load-form encoding)
    je short .branch_1bb
    db 0x66, 0xb, 0xed ; or bp, bp (load-form encoding)
    je short .branch_1bd
    cmp ch, 0
    jne short .branch_184
    rol edi, 1
    ror edi, 1
.branch_17a:
    dec bp
    je short .branch_1bd
    db 0x13, 0xc0 ; adc eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    jae short .branch_17a
.branch_184:
    inc bp
    cmp bp, 0x7fff
    je near .branch_1c7
    stc
    rcr edx, 1
    rcr eax, 1
    jae short .branch_1b9
    db 0x3, 0xff ; add edi, edi (load-form encoding)
    jne short .branch_1a0
    ror eax, 1
    rol eax, 1
.branch_1a0:
    adc eax, 0
    adc edx, 0
    jae short .branch_1b9
    rcr edx, 1
    rcr eax, 1
    inc bp
    cmp bp, 0x7fff
    je near .branch_1c7
.branch_1b9:
    jmp short .branch_1bd
.branch_1bb:
    db 0x8b, 0xeb ; mov ebp, ebx (load-form encoding)
.branch_1bd:
    db 0x3, 0xed ; add ebp, ebp (load-form encoding)
    rcr bp, 1
    db 0x8b, 0xf5 ; mov esi, ebp (load-form encoding)
    pop edi
    pop ebp
    ret
.branch_1c7:
    mov bp, 0x7fff
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov edx, 0x80000000
    jmp short .branch_1bd
    push edi
    push esi
    mov si, word [eax + 8]
    or si, 0x8000
    inc si
    jne short .branch_1ec
    mov esi, dword [eax + 4]
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    or esi, dword [eax]
    jne short .branch_23f
.branch_1ec:
    mov si, word [edx + 8]
    or si, 0x8000
    inc si
    jne short .branch_202
    mov esi, dword [edx + 4]
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    or esi, dword [edx]
    jne short .branch_23f
.branch_202:
    mov esi, dword [eax + 6]
    mov edi, dword [edx + 6]
    db 0x33, 0xfe ; xor edi, esi (load-form encoding)
    mov edi, 0
    js short .branch_247
    mov si, word [eax + 8]
    cmp si, word [edx + 8]
    jne short .branch_227
    mov edi, dword [eax + 4]
    cmp edi, dword [edx + 4]
    jne short .branch_227
    mov edi, dword [eax]
    cmp edi, dword [edx]
.branch_227:
    mov edi, 0
    je short .branch_23a
    rcr eax, 1
    db 0x33, 0xf0 ; xor esi, eax (load-form encoding)
.branch_232:
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    sbb edi, 0
    db 0x3, 0xff ; add edi, edi (load-form encoding)
    inc edi
.branch_23a:
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    pop esi
    pop edi
    ret
.branch_23f:
    mov eax, 2
    pop esi
    pop edi
    ret
.branch_247:
    or edi, dword [eax]
    or edi, dword [edx]
    or edi, dword [eax + 4]
    or edi, dword [edx + 4]
    mov ax, word [eax + 8]
    shl eax, 0x10
    mov ax, word [edx + 8]
    and eax, strict dword 0x7fff7fff
    db 0xb, 0xc7 ; or eax, edi (load-form encoding)
    mov edi, 0
    jne short .branch_232
    pop esi
    pop edi
    ret
    push esi
    push ecx
    push ebx
    mov si, word [edx + 8]
    mov ecx, dword [edx + 4]
    mov ebx, dword [edx]
    shl esi, 0x10
    mov si, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_297
    pop ebx
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    mov word [ebx + 8], si
    pop ecx
    pop esi
    ret
.branch_297:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne short .branch_2e2
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    jne short .branch_2e2
    test esi, 0x7fff0000
    jne short .branch_2e2
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_2cc
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_2cc
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    db 0x66, 0x3, 0xc0 ; add ax, ax (load-form encoding)
    jne short .branch_2cc
    mov al, 1
    mov ah, 0x81
    call FUNCTION_380A0
    mov edx, 0xc0000000
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov si, 0xffff
    jmp short .branch_2e1
.branch_2cc:
    mov al, 4
    mov ah, 0x83
    call FUNCTION_380A0
    mov edx, 0x80000000
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    or si, 0x7fff
.branch_2e1:
    ret
.branch_2e2:
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_2f3
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_2f3
    db 0x66, 0x3, 0xf6 ; add si, si (load-form encoding)
    jne short .branch_2f0
    ret
.branch_2f0:
    rcr si, 1
.branch_2f3:
    push ebp
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    push edi
    db 0x87, 0xce ; xchg esi, ecx (load-form encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    rol edi, 0x10
    sar edi, 0x10
    sar ecx, 0x10
    and edi, strict dword 0x80007fff
    and ecx, strict dword 0x80007fff
    rol edi, 0x10
    rol ecx, 0x10
    db 0x66, 0x3, 0xf9 ; add di, cx (load-form encoding)
    rol edi, 0x10
    rol ecx, 0x10
    db 0x66, 0xb, 0xff ; or di, di (load-form encoding)
    jne short .branch_32e
.branch_324:
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    dec di
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jns short .branch_324
.branch_32e:
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    jne short .branch_33d
.branch_333:
    db 0x3, 0xdb ; add ebx, ebx (load-form encoding)
    db 0x13, 0xf6 ; adc esi, esi (load-form encoding)
    dec cx
    db 0xb, 0xf6 ; or esi, esi (load-form encoding)
    jns short .branch_333
.branch_33d:
    db 0x66, 0x2b, 0xf9 ; sub di, cx (load-form encoding)
    add di, 0x3fff
    js short .branch_360
    cmp di, 0x7fff
    jb short .branch_360
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    mov di, 0x7fff
    mov edx, 0x80000000
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    jmp near .branch_438
.branch_360:
    cmp di, -0x40
    jge short .branch_371
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
    jmp near .branch_438
.branch_371:
    push edi
    push esi
    push ebx
    db 0x8b, 0xce ; mov ecx, esi (load-form encoding)
    db 0x8b, 0xfa ; mov edi, edx (load-form encoding)
    db 0x8b, 0xf0 ; mov esi, eax (load-form encoding)
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x3b, 0xcf ; cmp ecx, edi (load-form encoding)
    ja short .branch_383
    db 0x2b, 0xd1 ; sub edx, ecx (load-form encoding)
    inc eax
.branch_383:
    push eax
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    div ecx
    push eax
    xchg ebx, eax
    mul ebx
    xchg ecx, eax
    db 0x87, 0xda ; xchg edx, ebx (load-form encoding)
    mul edx
    db 0x3, 0xc3 ; add eax, ebx (load-form encoding)
    adc edx, 0
    mov ebx, dword [ebp - 0x10]
    test byte [ebp - 0x14], 1
    je short .branch_3a4
    db 0x3, 0xc3 ; add eax, ebx (load-form encoding)
    adc edx, dword [ebp - 0xc]
.branch_3a4:
    neg ecx
    db 0x1b, 0xf0 ; sbb esi, eax (load-form encoding)
    db 0x1b, 0xfa ; sbb edi, edx (load-form encoding)
    je short .branch_3be
.branch_3ac:
    sub dword [ebp - 0x18], 1
    sbb dword [ebp - 0x14], 0
    db 0x3, 0xcb ; add ecx, ebx (load-form encoding)
    adc esi, dword [ebp - 0xc]
    adc edi, 0
    jne short .branch_3ac
.branch_3be:
    db 0x8b, 0xfe ; mov edi, esi (load-form encoding)
    db 0x8b, 0xf1 ; mov esi, ecx (load-form encoding)
    mov ecx, dword [ebp - 0xc]
    db 0x3b, 0xcf ; cmp ecx, edi (load-form encoding)
    ja short .branch_3d3
    db 0x2b, 0xf9 ; sub edi, ecx (load-form encoding)
    add dword [ebp - 0x18], 1
    adc dword [ebp - 0x14], 0
.branch_3d3:
    db 0x8b, 0xd7 ; mov edx, edi (load-form encoding)
    db 0x8b, 0xc6 ; mov eax, esi (load-form encoding)
    div ecx
    push eax
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    je short .branch_40a
    xchg ebx, eax
    mul ebx
    xchg ecx, eax
    db 0x87, 0xda ; xchg edx, ebx (load-form encoding)
    mul edx
    db 0x3, 0xc3 ; add eax, ebx (load-form encoding)
    adc edx, 0
    neg ecx
    db 0x1b, 0xf0 ; sbb esi, eax (load-form encoding)
    db 0x1b, 0xfa ; sbb edi, edx (load-form encoding)
    je short .branch_40a
.branch_3f3:
    sub dword [ebp - 0x1c], 1
    sbb dword [ebp - 0x18], 0
    sbb dword [ebp - 0x14], 0
    add ecx, dword [ebp - 0x10]
    adc esi, dword [ebp - 0xc]
    adc edi, 0
    jne short .branch_3f3
.branch_40a:
    pop eax
    pop edx
    pop ebx
    add esp, 8
    pop edi
    dec di
    shr ebx, 1
    jae short .branch_41c
    rcr edx, 1
    rcr eax, 1
    inc edi
.branch_41c:
    db 0x66, 0xb, 0xff ; or di, di (load-form encoding)
    jg short .branch_438
    jne short .branch_427
    mov cl, 1
    jmp short .branch_42d
.branch_427:
    neg di
    db 0x66, 0x8b, 0xcf ; mov cx, di (load-form encoding)
.branch_42d:
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    shrd eax, edx, cl
    shrd edx, ebx, cl
    db 0x66, 0x2b, 0xff ; sub di, di (load-form encoding)
.branch_438:
    db 0x3, 0xff ; add edi, edi (load-form encoding)
    rcr di, 1
    db 0x8b, 0xf7 ; mov esi, edi (load-form encoding)
    pop edi
    pop ebp
    ret
    push esi
    push ecx
    push ebx
    mov si, word [edx + 8]
    mov ecx, dword [edx + 4]
    mov ebx, dword [edx]
    shl esi, 0x10
    mov si, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_46c
    pop ebx
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    mov word [ebx + 8], si
    pop ecx
    pop esi
    ret
.branch_46c:
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_47d
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_47d
    db 0x66, 0x3, 0xf6 ; add si, si (load-form encoding)
    jne short .branch_47a
    ret
.branch_47a:
    rcr si, 1
.branch_47d:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne short .branch_494
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    jne short .branch_494
    test esi, 0x7fff0000
    jne short .branch_494
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
    ret
.branch_494:
    push ebp
    push edi
    db 0x87, 0xce ; xchg esi, ecx (load-form encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    rol edi, 0x10
    sar edi, 0x10
    sar ecx, 0x10
    and edi, strict dword 0x80007fff
    and ecx, strict dword 0x80007fff
    db 0x3, 0xcf ; add ecx, edi (load-form encoding)
    sub cx, 0x3ffe
    jb short .branch_4c4
    cmp cx, 0x7fff
    jb short .branch_4c4
    jmp near .branch_55b
.branch_4c4:
    cmp cx, -0x40
    jge short .branch_4d5
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    jmp short .branch_551
    nop
    nop
    nop
.branch_4d5:
    push ecx
    db 0x2b, 0xed ; sub ebp, ebp (load-form encoding)
    push esi
    push edx
    push eax
    mul ebx
    xchg esi, eax
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    pop edx
    mul edx
    db 0x8b, 0xfa ; mov edi, edx (load-form encoding)
    db 0x3, 0xc8 ; add ecx, eax (load-form encoding)
    db 0x13, 0xfd ; adc edi, ebp (load-form encoding)
    db 0x13, 0xed ; adc ebp, ebp (load-form encoding)
    pop eax
    xchg ebx, eax
    mul ebx
    db 0x3, 0xc8 ; add ecx, eax (load-form encoding)
    db 0x13, 0xfa ; adc edi, edx (load-form encoding)
    adc ebp, 0
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    pop edx
    mul edx
    db 0x3, 0xc7 ; add eax, edi (load-form encoding)
    db 0x13, 0xd5 ; adc edx, ebp (load-form encoding)
    db 0x8b, 0xd9 ; mov ebx, ecx (load-form encoding)
    pop ecx
    js short .branch_50c
    db 0x3, 0xdb ; add ebx, ebx (load-form encoding)
    db 0x13, 0xc0 ; adc eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    dec cx
.branch_50c:
    db 0x3, 0xdb ; add ebx, ebx (load-form encoding)
    jae short .branch_538
    jne short .branch_51f
    db 0xb, 0xf6 ; or esi, esi (load-form encoding)
    setne bl
    shr ebx, 1
    jb short .branch_51f
    db 0x8b, 0xf0 ; mov esi, eax (load-form encoding)
    shr esi, 1
.branch_51f:
    adc eax, 0
    adc edx, 0
    jae short .branch_538
    rcr edx, 1
    rcr eax, 1
    inc cx
    cmp cx, 0x7fff
    je near .branch_55b
.branch_538:
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    jg short .branch_551
    jne short .branch_543
    mov cl, 1
    jmp short .branch_546
.branch_543:
    neg cx
.branch_546:
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    shrd eax, edx, cl
    shrd edx, ebx, cl
    db 0x66, 0x2b, 0xc9 ; sub cx, cx (load-form encoding)
.branch_551:
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    rcr cx, 1
    db 0x8b, 0xf1 ; mov esi, ecx (load-form encoding)
    pop edi
    pop ebp
    ret
.branch_55b:
    mov cx, 0x7fff
    mov edx, 0x80000000
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    jmp short .branch_551
    push ebx
    mov bl, 0xa0
    jmp short .branch_5c5
    push ebx
    mov bh, byte [eax + 9]
    push ecx
    mov cx, word [eax + 8]
    and cx, 0x7fff
    jne short .branch_581
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    jmp short .branch_5ba
.branch_581:
    sub cx, 0x3ffe
    jg short .branch_58e
    db 0x2, 0xff ; add bh, bh (load-form encoding)
    db 0x1b, 0xc0 ; sbb eax, eax (load-form encoding)
    jmp short .branch_5ba
.branch_58e:
    cmp cx, 0x1f
    jle short .branch_59b
    mov eax, 0x80000000
    jmp short .branch_5ba
.branch_59b:
    db 0x8a, 0xef ; mov ch, bh (load-form encoding)
    mov ebx, dword [eax]
    mov eax, dword [eax + 4]
    push edx
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    shld edx, eax, cl
    shl eax, cl
    db 0xb, 0xd8 ; or ebx, eax (load-form encoding)
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    pop edx
    db 0x2, 0xed ; add ch, ch (load-form encoding)
    jae short .branch_5ba
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    je short .branch_5b8
    inc eax
.branch_5b8:
    neg eax
.branch_5ba:
    pop ecx
    pop ebx
    ret
    push ebx
    mov bl, 0x1f
    jmp short .branch_5c5
    push ebx
    mov bl, 0x20
.branch_5c5:
    mov bh, byte [eax + 9]
    shr bh, 1
    db 0xa, 0xfb ; or bh, bl (load-form encoding)
    push ecx
    mov cx, word [eax + 8]
    and cx, 0x7fff
    sub cx, 0x3ffe
    jl short .branch_627
    cmp cx, 0x20
    jg short .branch_61f
    and bl, 0x3f
    db 0x3a, 0xcb ; cmp cl, bl (load-form encoding)
    jg short .branch_61f
    db 0x8a, 0xef ; mov ch, bh (load-form encoding)
    mov ebx, dword [eax]
    mov eax, dword [eax + 4]
    db 0x3, 0xdb ; add ebx, ebx (load-form encoding)
    rcr ch, 1
    cmp cl, 0x20
    jne short .branch_5fe
    db 0x2, 0xed ; add ch, ch (load-form encoding)
    jmp short .branch_60b
.branch_5fe:
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    shld ebx, eax, cl
    shl eax, cl
    db 0x2, 0xed ; add ch, ch (load-form encoding)
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
.branch_60b:
    mov cl, 0xff
    rcr cl, 1
    db 0x22, 0xe9 ; and ch, cl (load-form encoding)
    db 0x2, 0xed ; add ch, ch (load-form encoding)
    adc eax, 0
    db 0x2, 0xed ; add ch, ch (load-form encoding)
    jae short .branch_61c
    neg eax
.branch_61c:
    pop ecx
    pop ebx
    ret
.branch_61f:
    mov eax, 0x80000000
    pop ecx
    pop ebx
    ret
.branch_627:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    pop ecx
    pop ebx
    ret
    push ebx
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jns short .branch_63c
    neg eax
    mov edx, 0xbfff
    jmp short .branch_645
.branch_63c:
    pop ebx
    push ebx
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    mov edx, 0x3fff
.branch_645:
    push ecx
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    je short .branch_660
    bsr ecx, eax
    db 0x8a, 0xe9 ; mov ch, cl (load-form encoding)
    mov cl, 0x1f
    db 0x2a, 0xcd ; sub cl, ch (load-form encoding)
    shl eax, cl
    db 0x8a, 0xcd ; mov cl, ch (load-form encoding)
    movzx ecx, ch
    db 0x3, 0xca ; add ecx, edx (load-form encoding)
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    jmp short .branch_664
.branch_660:
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
.branch_664:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    mov word [ebx + 8], cx
    pop ecx
    pop ebx
    ret
    push ecx
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    shld edx, eax, 0xb
    shl eax, 0xb
    sar ecx, 0x14
    and cx, 0x7ff
    je short .branch_6b9
    cmp cx, 0x7ff
    je short .branch_694
    add cx, 0x3c00
    jmp short .branch_6b1
.branch_694:
    mov cx, 0x7fff
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_6b1
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_6b1
    push eax
    mov al, 1
    mov ah, 0x81
    call FUNCTION_380A0
    pop eax
    or edx, strict dword 0x40000000
.branch_6b1:
    or edx, strict dword 0x80000000
    jmp short .branch_6de
.branch_6b9:
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_6c5
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_6c5
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    jmp short .branch_6de
.branch_6c5:
    mov cx, 0x3c01
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_6d2
    xchg edx, eax
    sub cx, 0x20
.branch_6d2:
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    js short .branch_6de
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    dec cx
    jmp short .branch_6d2
.branch_6de:
    mov dword [ebx], eax
    mov dword [ebx + 4], edx
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    rcr cx, 1
    mov word [ebx + 8], cx
    pop ecx
    ret
    push edx
    push ecx
    push ebx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov edx, 0xffffff00
    mov eax, dword [ebx + 4]
    db 0x8b, 0xc8 ; mov ecx, eax (load-form encoding)
    shl ecx, 0x19
    mov cx, word [ebx + 8]
    jae short .branch_71d
    jne short .branch_70f
    cmp dword [ebx], 0
    jne short .branch_70f
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
.branch_70f:
    add eax, strict dword 0x100
    jae short .branch_71d
    mov eax, 0x80000000
    inc cx
.branch_71d:
    db 0x23, 0xc2 ; and eax, edx (load-form encoding)
    db 0x8b, 0xd9 ; mov ebx, ecx (load-form encoding)
    and cx, 0x7fff
    je short .branch_751
    add cx, 0xc080
    jns short .branch_733
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    jmp short .branch_751
.branch_733:
    cmp cx, 0xff
    jl short .branch_746
    mov eax, 0xfefffffe
    db 0x66, 0x3, 0xdb ; add bx, bx (load-form encoding)
    rcr eax, 1
    jmp short .branch_751
.branch_746:
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    shrd eax, ecx, 8
    db 0x66, 0x3, 0xdb ; add bx, bx (load-form encoding)
    rcr eax, 1
.branch_751:
    pop ebx
    pop ecx
    pop edx
    ret
    push ecx
    push ebx
    push esi
    mov cx, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    mov esi, 0xfffff800
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    shl ebx, 0x16
    jae short .branch_782
    jne short .branch_771
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
.branch_771:
    add eax, strict dword 0x800
    adc edx, 0
    jae short .branch_782
    mov edx, 0x80000000
    inc cx
.branch_782:
    db 0x23, 0xc6 ; and eax, esi (load-form encoding)
    db 0x8b, 0xd9 ; mov ebx, ecx (load-form encoding)
    and cx, 0x7fff
    add cx, 0xc400
    cmp cx, 0x7ff
    jae short .branch_7b8
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    jne short .branch_7a7
    shrd eax, edx, 0xc
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
    shr edx, 0xc
    jmp short .branch_7b1
.branch_7a7:
    shrd eax, edx, 0xb
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
    shrd edx, ecx, 0xb
.branch_7b1:
    db 0x66, 0x3, 0xdb ; add bx, bx (load-form encoding)
    rcr edx, 1
    jmp short .branch_818
.branch_7b8:
    cmp cx, 0xc400
    jb short .branch_7f2
    cmp cx, -0x34
    jl short .branch_7ec
    sub cx, 0xc
    neg cx
    cmp cl, 0x20
    jb short .branch_7da
    sub cl, 0x20
    db 0x8b, 0xf0 ; mov esi, eax (load-form encoding)
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
.branch_7da:
    shrd esi, eax, cl
    shrd eax, edx, cl
    shr edx, cl
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    adc eax, 0
    adc edx, 0
    jmp short .branch_7f0
.branch_7ec:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
.branch_7f0:
    jmp short .branch_818
.branch_7f2:
    shrd eax, edx, 0xb
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
    shr edx, 0xb
    db 0x66, 0x3, 0xdb ; add bx, bx (load-form encoding)
    rcr edx, 1
    or edx, strict dword 0x7ff00000
    cmp cx, 0x43ff
    je short .branch_818
    push eax
    mov al, 8
    mov ah, 0x84
    call FUNCTION_380A0
    pop eax
.branch_818:
    pop esi
    pop ebx
    pop ecx
    ret
    push ecx
    push ebx
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x8b, 0xc8 ; mov ecx, eax (load-form encoding)
    sar ecx, 0x17
    and cx, 0xff
    je short .branch_840
    add cx, 0x3f80
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    rcr cx, 1
    shl eax, 8
    or eax, strict dword 0x80000000
.branch_840:
    mov dword [ebx], edx
    mov dword [ebx + 4], eax
    mov word [ebx + 8], cx
    pop ebx
    pop ecx
    ret
