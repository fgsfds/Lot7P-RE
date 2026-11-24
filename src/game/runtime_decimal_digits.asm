bits 32

; Decimal arithmetic, errno helpers, and exception-callback entry.
runtime_decimal_digits:
.branch_0:
    push ebp
    push esi
    push edi
    push ecx
    push ebx
    push edx
    db 0x8b, 0xf0 ; mov esi, eax (load-form encoding)
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
.branch_e:
    mov al, byte [esi]
    cmp al, 0
    je short .branch_32
    db 0x8b, 0xfa ; mov edi, edx (load-form encoding)
    db 0x8b, 0xd9 ; mov ebx, ecx (load-form encoding)
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    db 0x3, 0xcb ; add ecx, ebx (load-form encoding)
    db 0x13, 0xd7 ; adc edx, edi (load-form encoding)
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    and al, 0xf
    db 0x3, 0xc8 ; add ecx, eax (load-form encoding)
    adc edx, 0
    inc esi
    jmp short .branch_e
.branch_32:
    db 0x8b, 0xc1 ; mov eax, ecx (load-form encoding)
    mov edi, 0x43300000
    call .branch_4b
    pop ebp
    mov dword [ebp + 4], edx
    mov dword [byte ebp + 0], eax
    pop ebx
    pop ecx
    pop edi
    pop esi
    pop ebp
    ret
.branch_4b:
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
    db 0xb, 0xf0 ; or esi, eax (load-form encoding)
    db 0xb, 0xf2 ; or esi, edx (load-form encoding)
    je short .branch_9d
    test edx, 0xfff00000
    jne short .branch_6f
.branch_5b:
    sub edi, strict dword 0x100000
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    db 0x13, 0xd2 ; adc edx, edx (load-form encoding)
    test edx, 0xfff00000
    je short .branch_5b
    jmp short .branch_95
.branch_6f:
    test edx, 0xffe00000
    je short .branch_95
.branch_77:
    add edi, strict dword 0x100000
    shr edx, 1
    rcr eax, 1
    rcr esi, 1
    test edx, 0xffe00000
    jne short .branch_77
    db 0x13, 0xf6 ; adc esi, esi (load-form encoding)
    adc eax, strict dword 0
    adc edx, 0
.branch_95:
    and edx, strict dword 0xfffff
    db 0xb, 0xd7 ; or edx, edi (load-form encoding)
.branch_9d:
    ret
    mov eax, 0xd
    jmp short .branch_aa
    mov eax, 0xe
.branch_aa:
    push edx
    mov edx, eax
    call FUNCTION_26546
    mov dword [eax], edx
    pop edx
    ret
    call dword [STATE_276C]
    ret
