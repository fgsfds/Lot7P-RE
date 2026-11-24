bits 32

; Extended math tail, integer square-root operations, and shared ten-byte Horner polynomial evaluators.
extended_math_tail:
.branch_0:
    push ebp
    push edi
    push esi
    push edx
    push ecx
    push ebx
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
    mov cx, word [edi + 8]
    and byte [edi + 9], 0x7f
    cmp word [edi + 8], 0
    jne short .branch_22
    cmp dword [edi + 4], 0
    jne short .branch_22
    cmp dword [edi], 0
.branch_22:
    je short .branch_8a
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    jns short .branch_43
    dec esi
    push strict dword 0xbfff
    push strict dword 0x80000000
    push 0
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    call FUNCTION_395DE
    xor byte [ebx + 9], 0x80
.branch_43:
    mov bx, word [edi + 8]
    add bx, 4
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    mov edx, dword [edi + 4]
    mov eax, dword [edi]
.branch_52:
    cmp bx, 0x3fff
    jb short .branch_63
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    db 0x13, 0xc9 ; adc ecx, ecx (load-form encoding)
    dec bx
    jmp short .branch_52
.branch_63:
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_69
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
.branch_69:
    jne short .branch_6f
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    jmp short .branch_7f
.branch_6f:
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    js short .branch_7b
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    dec bx
    jmp short .branch_6f
.branch_7b:
    sub bx, 4
.branch_7f:
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], bx
    jmp short .branch_8c
.branch_8a:
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
.branch_8c:
    push esi
    push ecx
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    shl esi, 0x10
    mov si, word [edi + 8]
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    call FUNCTION_39A12
    push eax
    push edx
    push esi
    mov ecx, 0xa6829a79
    mov ebx, 0x1bf21f8c
    and esi, strict dword 0xffff
    or esi, strict dword 0x40030000
    call FUNCTION_3960E
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    xchg dword [ebp + 8], eax
    xchg dword [ebp + 4], edx
    xchg dword [ebp], esi
    mov ecx, 0xec96f0d6
    mov ebx, 0x9d7bfdb
    and esi, strict dword 0xffff
    or esi, strict dword 0x3ffa0000
    call FUNCTION_39A12
    mov ecx, 0xe6d5051a
    mov ebx, 0xe536e187
    and esi, strict dword 0xffff
    or esi, strict dword 0x40010000
    call FUNCTION_3960E
    mov ebx, dword [edi]
    mov ecx, dword [edi + 4]
    rol esi, 0x10
    mov si, word [edi + 8]
    rol esi, 0x10
    call FUNCTION_39A12
    push eax
    push edx
    push esi
    xor esi, strict dword 0x8000
    rol esi, 0x10
    mov si, word [ebp]
    rol esi, 0x10
    mov ebx, dword [ebp + 8]
    mov ecx, dword [ebp + 4]
    call FUNCTION_3960E
    xchg dword [ebp - 4], eax
    xchg dword [ebp - 8], edx
    xchg dword [ebp - 0xc], esi
    rol esi, 0x10
    mov si, word [ebp]
    rol esi, 0x10
    mov ebx, dword [ebp + 8]
    mov ecx, dword [ebp + 4]
    call FUNCTION_3960E
    rol esi, 0x10
    mov si, word [ebp - 0xc]
    rol esi, 0x10
    pop ecx
    pop ecx
    pop ebx
    call FUNCTION_3983D
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    add esp, 0xc
    pop ecx
    lea esi, [POWER_FACTORS]
.branch_17b:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je short .branch_1b3
    shr ecx, 1
    jae short .branch_1ae
    push ecx
    push esi
    mov ax, word [edi + 8]
    mov ecx, dword [edi + 4]
    mov ebx, dword [edi]
    shl eax, 0x10
    mov ax, word cs:[esi + 8]
    mov edx, dword cs:[esi + 4]
    mov esi, dword cs:[esi]
    xchg esi, eax
    call FUNCTION_39A12
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop esi
    pop ecx
.branch_1ae:
    lea esi, [esi + 0xa]
    jmp short .branch_17b
.branch_1b3:
    pop esi
    add word [edi + 8], si
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    push strict dword 0xbfff
    push strict dword 0x80000000
    push 0
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    call FUNCTION_395DE
    pop ebx
    pop ecx
    pop edx
    pop esi
    pop edi
    pop ebp
    ret
    push edi
    push esi
    push edx
    push ecx
    push ebx
    mov cx, word [eax + 8]
    mov edx, dword [eax + 4]
    mov ebx, dword [eax]
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    jne short .branch_21a
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    jne short .branch_20f
    db 0x66, 0x3, 0xc9 ; add cx, cx (load-form encoding)
    je near .branch_29a
.branch_1f3:
    mov word [eax + 8], 0xffff
    mov dword [eax + 4], 0
    mov dword [eax], 0
.branch_206:
    or byte [eax + 7], 0xc0
    jmp near .branch_29a
.branch_20f:
    cmp cx, 0x7fff
    je near .branch_29a
.branch_21a:
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    and dh, 0x7f
    cmp dx, 0x7fff
    je short .branch_206
    db 0x66, 0x3, 0xc9 ; add cx, cx (load-form encoding)
    jb short .branch_206
    shr cx, 1
    je short .branch_237
    mov edx, dword [eax + 4]
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
    jae short .branch_1f3
.branch_237:
    mov edx, dword [eax + 4]
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
    push eax
    sub cx, 0x3fff
    sar cx, 1
    jb short .branch_24d
    shr edx, 1
    rcr ebx, 1
    rcr edi, 1
.branch_24d:
    add cx, 0x3fff
    mov word [eax + 8], cx
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    db 0x8b, 0xf2 ; mov esi, edx (load-form encoding)
    stc
    rcr esi, 1
    inc edx
    je short .branch_280
    dec edx
.branch_263:
    div esi
    dec esi
    db 0x3b, 0xf0 ; cmp esi, eax (load-form encoding)
    jbe short .branch_275
    inc esi
    db 0x3, 0xf0 ; add esi, eax (load-form encoding)
    rcr esi, 1
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    jmp short .branch_263
.branch_275:
    inc esi
    db 0x8b, 0xc8 ; mov ecx, eax (load-form encoding)
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    div esi
    db 0x3, 0xf1 ; add esi, ecx (load-form encoding)
    jmp short .branch_289
.branch_280:
    db 0x3b, 0xc6 ; cmp eax, esi (load-form encoding)
    je short .branch_292
    xchg edx, eax
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    div esi
.branch_289:
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    stc
    rcr esi, 1
    rcr eax, 1
    db 0x13, 0xc2 ; adc eax, edx (load-form encoding)
.branch_292:
    db 0x13, 0xd6 ; adc edx, esi (load-form encoding)
    pop esi
    mov dword [esi], eax
    mov dword [esi + 4], edx
.branch_29a:
    pop ebx
    pop ecx
    pop edx
    pop esi
    pop edi
    ret
    push esi
    push ecx
    push eax
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    mov si, word [eax + 8]
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call .branch_2c0
    pop ecx
    mov dword [ecx], eax
    mov dword [ecx + 4], edx
    mov word [ecx + 8], si
    pop ecx
    pop esi
    ret
.branch_2c0:
    push ebp
    push edi
    push ecx
    push ebx
    push esi
    push edx
    push eax
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    mov eax, dword cs:[edi]
    mov edx, dword cs:[edi + 4]
    mov si, word cs:[edi + 8]
.branch_2d7:
    rol esi, 0x10
    mov si, word [ebp + 8]
    rol esi, 0x10
    mov ebx, dword [ebp]
    mov ecx, dword [ebp + 4]
    call FUNCTION_39A12
    lea edi, [edi + 0xa]
    mov ebx, dword cs:[edi]
    mov ecx, dword cs:[edi + 4]
    rol esi, 0x10
    mov si, word cs:[edi + 8]
    rol esi, 0x10
    call FUNCTION_3960E
    dec dword [ebp + 0xc]
    jne short .branch_2d7
    add esp, 0x10
    pop ecx
    pop edi
    pop ebp
    ret
    push edi
    push esi
    push ecx
    push ebx
    push edx
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    shl esi, 0x10
    mov si, word [edi + 8]
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    call FUNCTION_39A12
    pop ecx
    pop ebx
    call .branch_2c0
    rol esi, 0x10
    mov ebx, dword [edi]
    mov ecx, dword [edi + 4]
    mov si, word [edi + 8]
    rol esi, 0x10
    call FUNCTION_39A12
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop ecx
    pop esi
    pop edi
    ret
    ret
