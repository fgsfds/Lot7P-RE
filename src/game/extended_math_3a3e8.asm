bits 32

; Extended math helper using the adjacent rational-polynomial coefficients.
extended_math_3a3e8:
.branch_0:
    push ebx
    push edx
    push eax
    push strict dword 0x3fff
    push strict dword 0x80000000
    push 0
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    call FUNCTION_395DE
    pop eax
    pop edx
    pop ebx
    push edi
    push esi
    push edx
    push ecx
    push ebx
    push eax
    call .branch_5c
    pop eax
    db 0x8b, 0xda ; mov ebx, edx (load-form encoding)
    push edx
    call FUNCTION_399E8
    pop edi
    mov si, word [edi + 8]
    mov ecx, dword [edi + 4]
    mov ebx, dword [edi]
    shl esi, 0x10
    mov si, 0x3fff
    mov edx, 0xb8aa3b29
    mov eax, 0x5c17f0bd
    call FUNCTION_39A12
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop ebx
    pop ecx
    pop edx
    pop esi
    pop edi
    ret
.branch_5c:
    push edi
    push esi
    push edx
    push ecx
    push ebx
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    mov cx, word [eax + 8]
    db 0x66, 0xb, 0xc9 ; or cx, cx (load-form encoding)
    js short .branch_6e
    jmp short .branch_6e
.branch_6e:
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    mov edx, 0x3ffe
    sub ecx, strict dword 0x3ffe
    push ecx
    mov word [edi + 8], dx
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov esi, 0xbffe3ffe
    mov ecx, 0x80000000
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    call FUNCTION_3960E
    cmp word [edi + 8], 0x3ffe
    jne short .branch_ad
    cmp dword [edi + 4], strict dword 0xb504f333
    jne short .branch_ad
    cmp dword [edi], strict dword 0xf9de6484
.branch_ad:
    jbe short .branch_c9
    and esi, strict dword 0xffff
    or esi, strict dword 0xbffe0000
    mov ecx, 0x80000000
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    call FUNCTION_3960E
    jmp short .branch_d5
.branch_c9:
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    dec dword [esp]
.branch_d5:
    push eax
    push edx
    push esi
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    dec si
    and esi, strict dword 0xffff
    or esi, strict dword 0x3ffe0000
    mov ecx, 0x80000000
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    call FUNCTION_3960E
    shl esi, 0x10
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    pop eax
    db 0x66, 0x8b, 0xf0 ; mov si, ax (load-form encoding)
    pop edx
    pop eax
    call FUNCTION_3983D
    push eax
    push edx
    push esi
    db 0x8b, 0xce ; mov ecx, esi (load-form encoding)
    shl esi, 0x10
    db 0x66, 0x8b, 0xf1 ; mov si, cx (load-form encoding)
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    call FUNCTION_39A12
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    mov ebx, 3
    lea ecx, [COEFFICIENTS_3A3C0]
    call EVALUATE_EXTENDED_POLYNOMIAL
    push eax
    push edx
    push esi
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    lea ecx, [COEFFICIENTS_3A3A2]
    mov ebx, 2
    call EVALUATE_EXTENDED_POLYNOMIAL
    pop ecx
    rol esi, 0x10
    db 0x66, 0x8b, 0xf1 ; mov si, cx (load-form encoding)
    rol esi, 0x10
    pop ecx
    pop ebx
    call FUNCTION_3983D
    mov ebx, dword [edi]
    mov ecx, dword [edi + 4]
    rol esi, 0x10
    mov si, word [edi + 8]
    rol esi, 0x10
    call FUNCTION_39A12
    rol esi, 0x10
    mov si, word [esp]
    rol esi, 0x10
    mov ecx, dword [esp + 4]
    mov ebx, dword [esp + 8]
    call FUNCTION_39A12
    rol esi, 0x10
    pop ecx
    db 0x66, 0x8b, 0xf1 ; mov si, cx (load-form encoding)
    rol esi, 0x10
    pop ecx
    pop ebx
    call FUNCTION_3960E
    pop ecx
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je short .branch_21e
    push eax
    push edx
    push esi
    db 0x8b, 0xd7 ; mov edx, edi (load-form encoding)
    db 0x8b, 0xc1 ; mov eax, ecx (load-form encoding)
    call FUNCTION_39BD2
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    and esi, strict dword 0xffff
    or esi, strict dword 0xbff20000
    mov ecx, 0xde8082e3
    mov ebx, 0x865435c
    call FUNCTION_39A12
    pop ecx
    rol esi, 0x10
    db 0x66, 0x8b, 0xf1 ; mov si, cx (load-form encoding)
    rol esi, 0x10
    pop ecx
    pop ebx
    call FUNCTION_3960E
    push eax
    push edx
    push esi
    mov eax, dword [edi]
    mov edx, dword [edi + 4]
    mov si, word [edi + 8]
    and esi, strict dword 0xffff
    or esi, strict dword 0x3ffe0000
    mov ecx, 0xb1800000
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    call FUNCTION_39A12
    pop ecx
    rol esi, 0x10
    db 0x66, 0x8b, 0xf1 ; mov si, cx (load-form encoding)
    rol esi, 0x10
    pop ecx
    pop ebx
    call FUNCTION_3960E
.branch_21e:
    mov dword [edi], eax
    mov dword [edi + 4], edx
    mov word [edi + 8], si
    pop ebx
    pop ecx
    pop edx
    pop esi
    pop edi
    ret
