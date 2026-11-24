bits 32

; Extended math and classification helpers; retain register-pair arithmetic and alternate entries.
extended_math_3a000:
.branch_0:
    push edi
    push esi
    push ecx
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    mov cx, word [edi + 8]
    shl cx, 1
    jne short .branch_3e
    test byte [edx + 9], 0x80
    je short .branch_29
    mov word [ebx + 8], 0x4000
    mov dword [ebx + 4], 0xc90fdaa2
    mov dword [ebx], 0x2168c235
    jmp short .branch_3c
.branch_29:
    mov word [ebx + 8], 0
    mov dword [ebx + 4], 0
    mov dword [ebx], 0
.branch_3c:
    jmp short .branch_b2
.branch_3e:
    mov cx, word [edx + 8]
    shl cx, 1
    jne short .branch_66
    mov ax, word [edi + 8]
    and ax, 0x8000
    or ax, 0x3fff
    mov word [ebx + 8], ax
    mov dword [ebx + 4], 0xc90fdaa2
    mov dword [ebx], 0x2168c235
    jmp short .branch_b2
.branch_66:
    mov ch, byte [edi + 9]
    call FUNCTION_39813
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    call .branch_b6
    mov dl, byte [ebx + 9]
    db 0xa, 0xed ; or ch, ch (load-form encoding)
    js short .branch_98
    db 0xa, 0xd2 ; or dl, dl (load-form encoding)
    jns short .branch_96
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    push strict dword 0x4000
    push strict dword 0xc90fdaa2
    push strict dword 0x2168c235
    call FUNCTION_395DE
.branch_96:
    jmp short .branch_b2
.branch_98:
    db 0xa, 0xd2 ; or dl, dl (load-form encoding)
    jle short .branch_b2
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    push strict dword 0xc000
    push strict dword 0xc90fdaa2
    push strict dword 0x2168c235
    call FUNCTION_395DE
.branch_b2:
    pop ecx
    pop esi
    pop edi
    ret
.branch_b6:
    push edi
    push esi
    push ecx
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    mov ch, 0
    mov cl, byte [edi + 9]
    and byte [edi + 9], 0x7f
    cmp word [edi + 8], 0x3fff
    jne short .branch_f8
    cmp dword [edi + 4], strict dword 0x80000000
    jne short .branch_f8
    cmp dword [edi], 0
    jne short .branch_f8
    mov dword [edi], 0x2168c235
    mov dword [edi + 4], 0xc90fdaa2
    mov ax, 0x3ffe
    and cl, 0x80
    db 0xa, 0xe1 ; or ah, cl (load-form encoding)
    mov word [edi + 8], ax
    pop ecx
    pop esi
    pop edi
    ret
.branch_f8:
    push edx
    push ebx
    cmp word [edi + 8], 0x3fff
    jl short .branch_12e
    push ecx
    mov si, word [edi + 8]
    mov ecx, dword [edi + 4]
    mov ebx, dword [edi]
    shl esi, 0x10
    mov si, 0x3fff
    mov edx, 0x80000000
    mov eax, 0
    call FUNCTION_3983D
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop ecx
    mov ch, 2
.branch_12e:
    mov ax, word [edi + 8]
    cmp ax, strict word 0x3ffd
    jne short .branch_149
    mov eax, dword [edi + 4]
    cmp eax, strict dword 0x8930a2f4
    jne short .branch_149
    mov eax, dword [edi]
    cmp eax, strict dword 0xf66ab09b
.branch_149:
    jbe short .branch_1bc
    push ecx
    mov ebx, 0xc265539e
    mov ecx, 0xddb3d742
    mov esi, 0x3fff0000
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    call FUNCTION_3960E
    push eax
    push edx
    push esi
    mov ebx, 0xc265539e
    mov ecx, 0xddb3d742
    mov esi, 0x3fff0000
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    call FUNCTION_39A12
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    mov ecx, 0x80000000
    rol esi, 0x10
    mov si, 0xbfff
    rol esi, 0x10
    call FUNCTION_3960E
    pop ebx
    shl ebx, 0x10
    db 0x66, 0x8b, 0xde ; mov bx, si (load-form encoding)
    db 0x8b, 0xf3 ; mov esi, ebx (load-form encoding)
    pop ecx
    pop ebx
    call FUNCTION_3983D
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop ecx
    or ch, 1
.branch_1bc:
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    lea edx, [ATAN_COEFFICIENTS]
    mov ebx, 8
    call EVALUATE_ODD_POLYNOMIAL
    shr ch, 1
    jae short .branch_1ea
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    push strict dword 0x3ffe
    push strict dword 0x860a91c1
    push strict dword 0x6b9b2c23
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    call FUNCTION_395DE
.branch_1ea:
    shr ch, 1
    jae short .branch_20a
    push strict dword 0xbfff
    push strict dword 0xc90fdaa2
    push strict dword 0x2168c235
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    call FUNCTION_395DE
    xor byte [ebx + 9], 0x80
.branch_20a:
    cmp cl, 0
    jns short .branch_213
    xor byte [edi + 9], 0x80
.branch_213:
    pop ebx
    pop edx
    pop ecx
    pop esi
    pop edi
    ret
    cmp word [eax + 8], 0
    jne short .branch_22e
    cmp dword [eax + 4], 0
    jne short .branch_22e
    cmp dword [eax], 0
    jne short .branch_22e
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    ret
.branch_22e:
    cmp word [edx + 8], 0
    jne short .branch_24e
    cmp dword [edx + 4], 0
    jne short .branch_24e
    cmp dword [edx], 0
    jne short .branch_24e
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    mov dword [eax], edx
    mov dword [eax + 4], edx
    mov word [eax + 8], dx
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    ret
.branch_24e:
    push ebp
    push esi
    push edi
    push edx
    push ecx
    push ebx
    push eax
    mov si, word [eax + 8]
    mov di, word [edx + 8]
    mov ecx, dword [edx + 4]
    mov ebx, dword [edx]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_27f
    pop ecx
    mov dword [ecx], eax
    mov dword [ecx + 4], edx
    mov word [ecx + 8], si
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    pop ebx
    pop ecx
    pop edx
    pop edi
    pop esi
    pop ebp
    ret
.branch_27f:
    push esi
    push edi
    and esi, strict dword 0x7fff
    and edi, strict dword 0x7fff
    db 0x2b, 0xf7 ; sub esi, edi (load-form encoding)
    jl short .branch_2de
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
.branch_293:
    db 0x3b, 0xca ; cmp ecx, edx (load-form encoding)
    jne short .branch_29f
    db 0x3b, 0xd8 ; cmp ebx, eax (load-form encoding)
    je near .branch_2a1
.branch_29f:
    jae short .branch_2a6
.branch_2a1:
    db 0x2b, 0xc3 ; sub eax, ebx (load-form encoding)
    db 0x1b, 0xd1 ; sbb edx, ecx (load-form encoding)
    stc
.branch_2a6:
    db 0x13, 0xff ; adc edi, edi (load-form encoding)
    dec esi
    jl near .branch_2bb
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    jb short .branch_2a1
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    js short .branch_293
    jmp short .branch_2a6
.branch_2bb:
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne short .branch_2c7
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_2c7
    jmp short .branch_2dc
.branch_2c7:
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    js short .branch_2d2
    db 0x13, 0xc0 ; adc eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    dec esi
    jmp short .branch_2c7
.branch_2d2:
    pop ecx
    push ecx
    and ecx, strict dword 0x7fff
    db 0x3, 0xf1 ; add esi, ecx (load-form encoding)
.branch_2dc:
    jmp short .branch_2e2
.branch_2de:
    db 0x3, 0xf7 ; add esi, edi (load-form encoding)
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
.branch_2e2:
    pop ecx
    pop ebx
    and ebx, strict dword 0x8000
    db 0xb, 0xf3 ; or esi, ebx (load-form encoding)
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_2f2
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
.branch_2f2:
    db 0x66, 0x33, 0xd9 ; xor bx, cx (load-form encoding)
    jns short .branch_2f9
    neg edi
.branch_2f9:
    ret
    push ebx
    push edx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov ax, word cs:[edi + EMPTY_TAG_MASKS]
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    and ax, word ds:[ebp + 8]
    db 0x66, 0x3b, 0xc2 ; cmp ax, dx (load-form encoding)
    jne short .branch_318
    mov al, 0x41
    mov dh, 0
    jmp short .branch_38b
.branch_318:
    not edx
    and word ds:[ebp + 8], dx
    mov ax, word [ebx + 8]
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    and dh, 0x80
    rol dh, 1
    shl dh, 1
    and ax, 0x7fff
    jne short .branch_34c
    mov eax, dword [ebx + 4]
    or eax, dword [ebx]
    mov al, 0x44
    jne short .branch_34a
    mov ax, word cs:[edi + CODE_37B34]
    or word ds:[ebp + 8], ax
    mov al, 0x40
.branch_34a:
    jmp short .branch_38b
.branch_34c:
    cmp ax, strict word 0x7fff
    jne short .branch_374
    mov ax, word cs:[edi + CODE_37B38]
    or word ds:[ebp + 8], ax
    cmp dword [ebx], 0
    jne short .branch_36c
    mov eax, dword [ebx + 4]
    cmp eax, strict dword 0x80000000
.branch_36c:
    mov al, 1
    jne short .branch_372
    mov al, 5
.branch_372:
    jmp short .branch_38b
.branch_374:
    test byte [ebx + 7], 0x80
    mov al, 4
    jne short .branch_38b
    mov ax, word cs:[edi + CODE_37B38]
    or word ds:[ebp + 8], ax
    mov al, 0x44
.branch_38b:
    db 0xa, 0xc6 ; or al, dh (load-form encoding)
    mov dx, word ds:[ebp + 4]
    and dx, 0xb8ff
    db 0xa, 0xf0 ; or dh, al (load-form encoding)
    mov word ds:[ebp + 4], dx
    pop edx
    pop ebx
    ret
