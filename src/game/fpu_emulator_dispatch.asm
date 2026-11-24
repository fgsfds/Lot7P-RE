bits 32

; x87 interrupt entry, prefix and ModR/M decoding, emulated stack/tag updates, and memory operation handlers.
fpu_emulator_dispatch:
.branch_0:
    sti
    sub esp, 0xc
    pushad
    push es
    push ds
    mov word [esp + 2], ss
    add dword [esp + 0x14], 0x18
    call .branch_1c
    pop ds
    pop es
    popad
    add esp, 0xc
    iretd
.branch_1c:
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    mov esi, dword [ebp + 0x38]
    mov ds, word [ebp + 0x3c]
    mov cx, word [ebp + 4]
    mov dx, word [ebp + 6]
    mov al, byte [esi]
    cmp al, 0x9b
    jbe near .branch_a8
.branch_36:
    db 0x8a, 0xd8 ; mov bl, al (load-form encoding)
    and bl, 0xf8
    cmp bl, 0xd8
    jne near .branch_14f
    mov ah, byte [esi + 1]
    add esi, 2
    and al, 7
    cmp ah, 0xc0
    jae near .branch_105
    db 0x8a, 0xdc ; mov bl, ah (load-form encoding)
    db 0x8a, 0xfc ; mov bh, ah (load-form encoding)
    shr bh, 3
    and ebx, strict dword 0x1807
    db 0xa, 0xdf ; or bl, bh (load-form encoding)
    mov bh, 0
    call dword cs:[ebx*4 + ADDRESS_MODE_TABLE]
    o16 mov es, cx
    mov dword [ebp + 0x38], esi
    db 0x8b, 0xf3 ; mov esi, ebx (load-form encoding)
    db 0x8a, 0xdc ; mov bl, ah (load-form encoding)
    and ebx, 0x38
    db 0xa, 0xd8 ; or bl, al (load-form encoding)
    call FUNCTION_25848
    lea ebp, [EMULATOR_CONTEXT]
    mov edi, dword ds:[ebp + 4]
    and edi, strict dword 0x3800
    shr edi, 0xb
    lea edi, [edi + edi*4]
    db 0x3, 0xff ; add edi, edi (load-form encoding)
    jmp dword cs:[ebx*4 + MEMORY_OPERATION_TABLE]
.branch_a2:
    mov al, byte [esi]
    cmp al, 0x9b
    ja short .branch_36
.branch_a8:
    je short .branch_ce
    cmp al, 0x26
    je short .branch_ec
    cmp al, 0x2e
    je short .branch_d1
    cmp al, 0x36
    je short .branch_e3
    cmp al, 0x3e
    je short .branch_da
    cmp al, 0x64
    je short .branch_f5
    cmp al, 0x65
    je short .branch_fd
    cmp al, 0x66
    je short .branch_ce
    cmp al, 0x67
    jne near .branch_36
.branch_ce:
    inc esi
    jmp short .branch_a2
.branch_d1:
    mov cx, word [ebp + 0x3c]
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_da:
    mov cx, word [ebp + 4]
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_e3:
    mov cx, word [ebp + 6]
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_ec:
    mov cx, word [ebp + 8]
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_f5:
    mov cx, fs
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_fd:
    mov cx, gs
    db 0x8b, 0xd1 ; mov edx, ecx (load-form encoding)
    inc esi
    jmp short .branch_a2
.branch_105:
    mov dword [ebp + 0x38], esi
    call FUNCTION_25848
    lea ebp, [EMULATOR_CONTEXT]
    db 0x8a, 0xd4 ; mov dl, ah (load-form encoding)
    and edx, 0x38
    db 0xa, 0xd0 ; or dl, al (load-form encoding)
    mov edi, dword ds:[ebp + 4]
    and edi, strict dword 0x3800
    shr edi, 0xb
    db 0x8a, 0xdc ; mov bl, ah (load-form encoding)
    and ebx, 7
    db 0x8b, 0xf3 ; mov esi, ebx (load-form encoding)
    cmp ax, strict word 0xf801
    jne short .branch_138
    mov si, 1
.branch_138:
    db 0x3, 0xf7 ; add esi, edi (load-form encoding)
    and esi, 7
    lea edi, [edi + edi*4]
    db 0x3, 0xff ; add edi, edi (load-form encoding)
    lea esi, [esi + esi*4]
    db 0x3, 0xf6 ; add esi, esi (load-form encoding)
    jmp dword cs:[edx*4 + REGISTER_OPERATION_TABLE]
.branch_14f:
    ret
    lea ebx, [edi + ebp + 0x1c]
    mov edx, 0xffffff00
    mov eax, dword [ebx + 4]
    shl eax, 0x19
    jae short .branch_17e
    jne short .branch_16a
    cmp dword [ebx], 0
    jne short .branch_16a
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
.branch_16a:
    add dword [ebx + 4], strict dword 0x100
    jae short .branch_17e
    mov dword [ebx + 4], 0x80000000
    inc word [ebx + 8]
.branch_17e:
    and dword [ebx + 4], edx
    mov dword [ebx], 0
    jmp near .branch_1c
    lea ebx, [edi + ebp + 0x1c]
    mov edx, 0xfffff800
    mov eax, dword [ebx]
    shl eax, 0x16
    jae short .branch_1b7
    jne short .branch_1a0
    db 0x3, 0xd2 ; add edx, edx (load-form encoding)
.branch_1a0:
    add dword [ebx], strict dword 0x800
    adc dword [ebx + 4], 0
    jae short .branch_1b7
    mov dword [ebx + 4], 0x80000000
    inc word [ebx + 8]
.branch_1b7:
    and dword [ebx], edx
    jmp near .branch_1c
.branch_1be:
    inc eax
    mov dx, word ds:[ebp + 4]
    and dx, 0xb8ff
    or dh, byte cs:[eax + COMPARISON_FLAGS]
    mov word ds:[ebp + 4], dx
.branch_1d5:
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    jmp near .branch_1c
.branch_210:
    inc eax
    mov dx, word ds:[ebp + 4]
    and dx, 0xb8ff
    or dh, byte cs:[eax + COMPARISON_FLAGS]
    mov word ds:[ebp + 4], dx
    jmp near .branch_1c
    or byte ds:[ebp + 4], al
    test byte ds:[ebp], al
    jne short .branch_279
    push esi
    push edi
    push ecx
    push es
    push ds
    sub esp, 0x6c
    mov cx, ss
    o16 mov es, cx
    db 0x8b, 0xf5 ; mov esi, ebp (load-form encoding)
    db 0x8b, 0xfc ; mov edi, esp (load-form encoding)
    mov ecx, 0x1b
    cld
    rep movsd
    movzx eax, ah
    call dword [STATE_276C]
    mov cx, ds
    o16 mov es, cx
    mov cx, ss
    o16 mov ds, cx
    db 0x8b, 0xfd ; mov edi, ebp (load-form encoding)
    db 0x8b, 0xf4 ; mov esi, esp (load-form encoding)
    mov ecx, 0x1b
    cld
    rep movsd
    add esp, 0x6c
    pop ds
    pop es
    pop ecx
    pop edi
    pop esi
.branch_279:
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x28]
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x24]
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x20]
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x1c]
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x18]
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    ret
    mov ebx, dword [esi]
    add esi, 4
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0x10]
    ret
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    add ebx, dword [ebp + 0xc]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x28]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x24]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x20]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x1c]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x18]
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x14]
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0x10]
    ret
    movsx ebx, byte [esi]
    inc esi
    add ebx, dword [ebp + 0xc]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x28]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x24]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x20]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x1c]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x18]
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x14]
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0x10]
    ret
    mov ebx, dword [esi]
    add esi, 4
    add ebx, dword [ebp + 0xc]
    ret
    mov bl, byte [esi]
    inc esi
    push ebx
    and bl, 7
    db 0x8a, 0xfc ; mov bh, ah (load-form encoding)
    shr bh, 3
    and bh, 0x18
    db 0xa, 0xdf ; or bl, bh (load-form encoding)
    mov bh, 0
    call dword cs:[ebx*4 + STACK_ADDRESS_MODE_TABLE]
    pop edx
    push ecx
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    and dl, 0x38
    cmp dl, 0x20
    je short .branch_372
    shr edx, 1
    neg edx
    mov edx, dword [ebp + edx + 0x28]
    shr cl, 6
    shl edx, cl
    db 0x3, 0xda ; add ebx, edx (load-form encoding)
.branch_372:
    pop ecx
    ret
    jmp near .branch_1c
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_210
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_1be
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39DC2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword es:[esi]
    lea edx, [edi + ebp + 0x1c]
    call FUNCTION_39DC2
    jmp near .branch_1c
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39C94
    mov dword es:[esi], eax
    jmp near .branch_1c
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39C94
    mov dword es:[esi], eax
    jmp near .branch_1d5
    mov ecx, 7
    push ds
    push es
    mov ax, es
    mov dx, ds
    o16 mov es, dx
    o16 mov ds, ax
    db 0x8b, 0xfd ; mov edi, ebp (load-form encoding)
    rep movsd
    pop es
    pop ds
    jmp near .branch_1c
    mov ax, word es:[esi]
    mov word ds:[ebp], ax
    and ax, 0x300
    cmp ax, strict word 0x300
    jne short .branch_504
    lea edx, [EMULATOR_DISPATCH]
    mov dword ds:[ebp + 0x76], edx
    jmp short .branch_520
.branch_504:
    cmp ax, strict word 0x200
    jne short .branch_516
    lea edx, [ROUND_MANTISSA_64]
    mov dword ds:[ebp + 0x76], edx
    jmp short .branch_520
.branch_516:
    lea edx, [ROUND_MANTISSA_32]
    mov dword ds:[ebp + 0x76], edx
.branch_520:
    jmp near .branch_1c
    mov ecx, 7
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    db 0x8b, 0xfe ; mov edi, esi (load-form encoding)
    db 0x8b, 0xf5 ; mov esi, ebp (load-form encoding)
    rep movsd
    db 0x8b, 0xfb ; mov edi, ebx (load-form encoding)
    jmp near .branch_1c
    mov ax, word ds:[ebp]
    mov word es:[esi], ax
    jmp near .branch_1c
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_210
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_1be
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword es:[esi]
    lea edx, [edi + ebp + 0x1c]
    call FUNCTION_39BD2
    jmp near .branch_1c
    lea ebx, [edi + ebp + 0x1c]
    push dword [ebx]
    push dword [ebx + 4]
    push dword [ebx + 6]
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39B63
    mov dword es:[esi], eax
    lea ebx, [edi + ebp + 0x1c]
    pop dword [ebx + 6]
    pop dword [ebx + 4]
    pop dword [ebx]
    jmp near .branch_1c
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39B63
    mov dword es:[esi], eax
    jmp near .branch_1d5
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_210
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_1be
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [ebp + 0x6c]
    call FUNCTION_39C18
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword es:[esi]
    mov dword [edi + ebp + 0x1c], eax
    mov eax, dword es:[esi + 4]
    mov dword [edi + ebp + 0x20], eax
    mov ax, word es:[esi + 8]
    mov word [edi + ebp + 0x24], ax
    jmp near .branch_1c
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword es:[esi]
    mov edx, dword es:[esi + 4]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39C18
    jmp near .branch_1c
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39CFB
    mov dword es:[esi], eax
    mov dword es:[esi + 4], edx
    jmp near .branch_1c
    mov eax, dword [edi + ebp + 0x1c]
    mov dword es:[esi], eax
    mov eax, dword [edi + ebp + 0x20]
    mov dword es:[esi + 4], eax
    mov ax, word [edi + ebp + 0x24]
    mov word es:[esi + 8], ax
    jmp near .branch_1d5
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39CFB
    mov dword es:[esi], eax
    mov dword es:[esi + 4], edx
    jmp near .branch_1d5
    mov ecx, 7
    push ds
    push es
    mov ax, es
    mov dx, ds
    o16 mov es, dx
    o16 mov ds, ax
    db 0x8b, 0xfd ; mov edi, ebp (load-form encoding)
    rep movsd
    mov ebx, dword es:[ebp + 4]
    and ebx, strict dword 0x3800
    shr ebx, 0xb
    lea ebx, [ebx + ebx*4]
    db 0x3, 0xdb ; add ebx, ebx (load-form encoding)
    mov ecx, 8
.branch_8e0:
    lea edi, [ebp + ebx + 0x1c]
    movsd
    movsd
    movsw
    movzx ebx, word cs:[ebx + STACK_NEXT_OFFSETS]
    loop .branch_8e0
    pop es
    pop ds
    jmp near .branch_1c
    mov ecx, 7
    db 0x8b, 0xdf ; mov ebx, edi (load-form encoding)
    db 0x8b, 0xfe ; mov edi, esi (load-form encoding)
    db 0x8b, 0xf5 ; mov esi, ebp (load-form encoding)
    rep movsd
    mov ecx, 8
.branch_90b:
    lea esi, [ebx + ebp + 0x1c]
    movsd
    movsd
    movsw
    movzx ebx, word cs:[ebx + STACK_NEXT_OFFSETS]
    loop .branch_90b
    db 0x8b, 0xfb ; mov edi, ebx (load-form encoding)
    jmp near FUNCTION_39083
    mov ax, word ds:[ebp + 4]
    mov word es:[esi], ax
    jmp near .branch_1c
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_210
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near .branch_1be
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    mov ax, word es:[esi]
    cwde
    lea edx, [ebp + 0x6c]
    call FUNCTION_39BD2
    lea eax, [ebp + 0x6c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov ax, word es:[esi]
    cwde
    lea edx, [edi + ebp + 0x1c]
    call FUNCTION_39BD2
    jmp near .branch_1c
    lea ebx, [edi + ebp + 0x1c]
    push dword [ebx]
    push dword [ebx + 4]
    push dword [ebx + 6]
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39B63
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cwde
    db 0x3b, 0xc2 ; cmp eax, edx (load-form encoding)
    je short .branch_aa3
    mov ax, 0x8000
.branch_aa3:
    mov word es:[esi], ax
    lea ebx, [edi + ebp + 0x1c]
    pop dword [ebx + 6]
    pop dword [ebx + 4]
    pop dword [ebx]
    jmp near .branch_1c
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39B63
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cwde
    db 0x3b, 0xc2 ; cmp eax, edx (load-form encoding)
    je short .branch_adf
    mov ax, 0x8000
.branch_adf:
    mov word es:[esi], ax
    jmp near .branch_1d5
    jmp near .branch_1c
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword es:[esi]
    lea edx, [edi + ebp + 0x1c]
    call FUNCTION_39BE3
    jmp near .branch_1c
    jmp near .branch_1d5
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_39B68
    mov dword es:[esi], eax
    jmp near .branch_1d5
    jmp near .branch_1c
    jmp dword cs:[ebx*4 + REGISTER_D9_SUBDISPATCH]
