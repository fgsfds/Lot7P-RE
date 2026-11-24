bits 32

; Extended trigonometric reduction and polynomial evaluation helper.
extended_math_3a6dc:
.branch_0:
    push ebp
    push edi
    push edx
    push ecx
    push ebx
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    sub esp, 0xc
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    mov cx, word [eax + 8]
    and cx, 0x7fff
    sub cx, 0x3ffe
    cmp cx, 0x20
    jl short .branch_22
.branch_22:
    push ecx
    push esi
    push edi
    mov si, word [eax + 8]
    mov di, 0x3ffe
    mov ecx, 0xc90fdaa2
    mov ebx, 0x2168c235
    mov edx, dword [eax + 4]
    mov eax, dword [eax]
    call FUNCTION_3A27F
    pop ecx
    mov dword [ecx], eax
    mov dword [ecx + 4], edx
    mov word [ecx + 8], si
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    pop esi
    test byte [edi + 9], 0x80
    je short .branch_71
    push eax
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    push strict dword 0x3ffe
    push strict dword 0xc90fdaa2
    push strict dword 0x2168c235
    call FUNCTION_395DE
    pop eax
    dec eax
.branch_71:
    db 0x8b, 0xde ; mov ebx, esi (load-form encoding)
    db 0x8a, 0xe3 ; mov ah, bl (load-form encoding)
    and bl, 2
    db 0x2, 0xc3 ; add al, bl (load-form encoding)
    and al, 7
    push eax
    test al, 1
    je short .branch_9d
    push strict dword 0xbffe
    push strict dword 0xc90fdaa2
    push strict dword 0x2168c235
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    call FUNCTION_395DE
    xor byte [ebx + 9], 0x80
.branch_9d:
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    mov cx, word [edi + 8]
    sub cx, 0x3ffe
    cmp cx, -0x20
    jge short .branch_c7
    mov dword [ebp - 0xc], 0
    mov dword [ebp - 8], 0x80000000
    mov word [ebp - 4], 0x3fff
    jmp near .branch_15e
.branch_c7:
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    js short .branch_d0
    mov cx, 0
.branch_d0:
    neg cx
    cmp cx, 8
    jle short .branch_dd
    mov cx, 8
.branch_dd:
    mov cx, word cs:[nosplit ecx*2 + COEFFICIENT_START_INDEXES]
    push ecx
    mov eax, dword [ebp - 0x14]
    inc al
    and al, 2
    jne short .branch_f7
    cmp ah, 1
    je short .branch_f7
    jmp short .branch_135
.branch_f7:
    push eax
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    shl esi, 0x10
    mov si, word [edi + 8]
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    call FUNCTION_39A12
    mov ecx, dword [ebp - 0x18]
    mov ebx, 8
    db 0x2b, 0xd9 ; sub ebx, ecx (load-form encoding)
    lea ecx, [ecx + ecx*4]
    lea ecx, [nosplit ecx*2 + COSINE_COEFFICIENTS]
    call EVALUATE_EXTENDED_POLYNOMIAL
    mov dword [ebp - 0xc], eax
    mov dword [ebp - 8], edx
    mov word [ebp - 4], si
    pop eax
.branch_135:
    cmp al, 0
    je short .branch_140
    cmp ah, 1
    je short .branch_140
    jmp short .branch_15e
.branch_140:
    db 0x8b, 0xc7 ; mov eax, edi (load-form encoding)
    mov ecx, dword [ebp - 0x18]
    mov ebx, 8
    db 0x2b, 0xd9 ; sub ebx, ecx (load-form encoding)
    lea ecx, [ecx + ecx*4]
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    lea edx, [SINE_COEFFICIENTS]
    db 0x3, 0xd1 ; add edx, ecx (load-form encoding)
    call EVALUATE_ODD_POLYNOMIAL
.branch_15e:
    mov eax, dword [ebp - 0x14]
    inc al
    and al, 2
    je short .branch_173
    mov eax, dword [ebp - 0xc]
    mov edx, dword [ebp - 8]
    mov si, word [ebp - 4]
    jmp short .branch_17c
.branch_173:
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
.branch_17c:
    mov ecx, dword [ebp - 0x14]
    test cl, 4
    je short .branch_189
    xor si, 0x8000
.branch_189:
    cmp ch, 1
    jne short .branch_1e6
    rol esi, 0x10
    add cl, 2
    db 0x8a, 0xd9 ; mov bl, cl (load-form encoding)
    inc bl
    and bl, 2
    je short .branch_1ac
    and cl, 4
    mov ebx, dword [ebp - 0xc]
    mov ecx, dword [ebp - 8]
    mov si, word [ebp - 4]
    jmp short .branch_1b8
.branch_1ac:
    and cl, 4
    mov ebx, dword [edi]
    mov ecx, dword [edi + 4]
    mov si, word [edi + 8]
.branch_1b8:
    je short .branch_1c0
    xor esi, strict dword 0x8000
.branch_1c0:
    rol esi, 0x10
    db 0xb, 0xdb ; or ebx, ebx (load-form encoding)
    jne short .branch_1e1
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne short .branch_1e1
    test esi, 0x7fff0000
    jne short .branch_1e1
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov edx, 0x80000000
    or si, 0x7fff
    jmp short .branch_1e6
.branch_1e1:
    call FUNCTION_3983D
.branch_1e6:
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    db 0x8b, 0xe5 ; mov esp, ebp (load-form encoding)
    pop ebx
    pop ecx
    pop edx
    pop edi
    pop ebp
    ret
    push esi
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
    call .branch_0
    pop esi
    ret
    push esi
    mov esi, 2
    call .branch_0
    pop esi
    ret
    push esi
    mov esi, 1
    call .branch_0
    pop esi
    ret
