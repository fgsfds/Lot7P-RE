bits 32

; Runtime string output and decimal digit arithmetic using the high-word-first power table.
runtime_output_and_digits:
.branch_0:
    push ebx
    push ecx
    push esi
    push edi
    mov ecx, eax
    mov ebx, edx
    cmp dword [edx + 8], 0
    jne short .branch_15
    mov eax, edx
    call FUNCTION_26552
.branch_15:
    xor edi, edi
    test byte [ebx + 0xd], 4
    je short .branch_2a
    and byte [ebx + 0xd], 0xfb
    mov edi, 1
    or byte [ebx + 0xd], 2
.branch_2a:
    xor esi, esi
.branch_2c:
    xor eax, eax
    mov al, byte [ecx]
    inc ecx
    test eax, eax
    je short .branch_43
    mov edx, ebx
    call FUNCTION_2E64E
    cmp eax, -1
    jne short .branch_2c
    mov esi, eax
.branch_43:
    test edi, edi
    je short .branch_5c
    and byte [ebx + 0xd], 0xfd
    or byte [ebx + 0xd], 4
    test esi, esi
    jne short .branch_5c
    mov eax, ebx
    call FUNCTION_2649B
    mov esi, eax
.branch_5c:
    mov eax, esi
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
    push edi
    push ecx
    call FUNCTION_3B9BC
    inc eax
    lea edi, [edi + eax*8]
    mov ecx, dword [edx]
    mov edx, dword [edx + 4]
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
.branch_75:
    cmp edx, dword cs:[edi]
    jne short .branch_7e
    cmp ecx, dword cs:[edi + 4]
.branch_7e:
    jb short .branch_86
    add edi, 8
    inc eax
    jmp short .branch_75
.branch_86:
    sub edi, 8
.branch_89:
    cmp edx, dword cs:[edi]
    jne short .branch_92
    cmp ecx, dword cs:[edi + 4]
.branch_92:
    jae short .branch_9a
    sub edi, 8
    dec eax
    jmp short .branch_89
.branch_9a:
    pop ecx
    pop edi
    ret
    push ebx
    push ecx
    push edx
    push ebp
    push esi
    push edx
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    mov ecx, dword [byte ebp + 0]
    mov ebx, dword [ebp + 4]
    db 0x8b, 0xeb ; mov ebp, ebx (load-form encoding)
    and ebp, strict dword 0xfff00000
    db 0x33, 0xdd ; xor ebx, ebp (load-form encoding)
    xor ebx, strict dword 0x100000
    shr ebp, 0x14
    sub ebp, strict dword 0x433
    je short .branch_100
    jbe short .branch_d1
.branch_c8:
    shl ecx, 1
    rcl ebx, 1
    dec ebp
    jne short .branch_c8
    jmp short .branch_100
.branch_d1:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    db 0x2b, 0xf6 ; sub esi, esi (load-form encoding)
.branch_d5:
    shr ebx, 1
    rcr ecx, 1
    rcr eax, 1
    db 0x13, 0xf6 ; adc esi, esi (load-form encoding)
    inc ebp
    jne short .branch_d5
    mov edx, 0xa
    mul edx
    cmp edx, 5
    jb short .branch_100
    jne short .branch_fa
    db 0xb, 0xc6 ; or eax, esi (load-form encoding)
    jne short .branch_fa
    test ecx, 1
    je short .branch_100
.branch_fa:
    add ecx, 1
    adc ebx, 0
.branch_100:
    pop ebp
    mov dword [byte ebp + 0], ecx
    mov dword [ebp + 4], ebx
    pop esi
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
    push ebp
    push edi
    push ecx
    push ebx
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    mov ecx, dword [byte ebp + 0]
    mov eax, dword [ebp + 4]
    db 0x8b, 0xea ; mov ebp, edx (load-form encoding)
    db 0x3, 0xeb ; add ebp, ebx (load-form encoding)
    mov byte [byte ebp + 0], 0
    push eax
.branch_122:
    pop eax
    mov edi, 0x2710
    db 0x2b, 0xd2 ; sub edx, edx (load-form encoding)
    db 0xb, 0xc0 ; or eax, eax (load-form encoding)
    jne near .branch_13d
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne near .branch_13f
    push eax
    jmp short .branch_155
.branch_13d:
    div edi
.branch_13f:
    xchg ecx, eax
    div edi
    xchg ecx, eax
    push eax
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    mov dl, 0x64
    div dl
    db 0x8a, 0xd4 ; mov dl, ah (load-form encoding)
    mov ah, 0
    aam 0xa
    xchg edx, eax
    mov ah, 0
    aam 0xa
.branch_155:
    add ax, 0x3030
    add dx, 0x3030
    sub ebp, 4
    mov byte [ebp + 3], al
    dec ebx
    je short .branch_179
    mov byte [ebp + 2], ah
    dec ebx
    je short .branch_179
    mov byte [ebp + 1], dl
    dec ebx
    je short .branch_179
    mov byte [byte ebp + 0], dh
    dec ebx
    jne short .branch_122
.branch_179:
    pop eax
    pop ebx
    pop ecx
    pop edi
    pop ebp
    ret
