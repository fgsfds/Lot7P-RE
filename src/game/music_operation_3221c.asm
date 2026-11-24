bits 32

; Music engine operation at original retail campaign entry 0x3221c; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_3221c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 8
    mov ebx, eax
    shl eax, 5
    add eax, ebx
    mov ebx, MUSIC_CHANNELS
    add ebx, eax
    lea eax, [edx*8]
    add eax, edx
    add eax, eax
    add eax, strict dword MUSIC_NOTE_RECORDS
    xor ecx, ecx
    mov cl, byte [eax + 0xe]
    test ecx, ecx
    je short .branch_37
    movzx edi, byte [eax + 0xf]
    jmp short .branch_40
.branch_37:
    mov edi, dword [ebx]
    mov cl, byte [edi + 0x44]
    movzx edi, byte [edi + 0x43]
.branch_40:
    mov eax, dword [ebx]
    xor edx, edx
    mov dl, byte [eax + 0x3e]
    xor eax, eax
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov esi, 0xff
    xor edx, edx
    div esi
    lea edx, [ecx + 1]
    shr edx, 3
    mov ecx, edx
    mov esi, eax
    sar ecx, 1
    sub esi, ecx
    cmp esi, 5
    jae short .branch_6f
    lea eax, [ecx + 5]
.branch_6f:
    lea esi, [eax + ecx]
    mov dword [ebp - 0x18], esi
    mov esi, edx
    and esi, 1
    mov dword [ebp - 0x14], esi
    mov esi, dword [ebp - 0x18]
    add esi, dword [ebp - 0x14]
    cmp esi, strict dword 0xfb
    jbe short .branch_97
    mov eax, 0xfb
    mov esi, dword [ebp - 0x14]
    sub eax, ecx
    sub eax, esi
.branch_97:
    mov ah, al
    sub ah, cl
    mov byte [ebx + 0xe], ah
    add al, cl
    mov ah, dl
    and ah, 1
    xor edx, edx
    add al, ah
    mov dl, al
    mov byte [ebx + 0xf], al
    xor eax, eax
    mov esi, edx
    mov al, byte [ebx + 0xe]
    sub esi, eax
    shl esi, 4
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    imul edi, edi, 0x91e
    shl eax, 4
    imul esi, eax
    xor edx, edx
    add edi, strict dword 0x1388
    mov eax, 0x4c4b40
    div edi
    xor ecx, ecx
    imul edi, eax, 0x186a0
.branch_e5:
    cmp esi, edi
    ja short .branch_f2
    shl esi, 3
    inc ecx
    cmp ecx, 3
    jle short .branch_e5
.branch_f2:
    cmp ecx, 3
    jle short .branch_fc
    mov ecx, 3
.branch_fc:
    mov eax, edi
    shr eax, 1
    xor edx, edx
    add eax, esi
    div edi
    mov byte [ebx + 0x10], al
    cmp al, 0x3f
    jbe short .branch_111
    mov byte [ebx + 0x10], 0x3f
.branch_111:
    mov al, cl
    mov dl, byte [ebx + 0x10]
    shl al, 6
    or dl, al
    mov byte [ebx + 0x10], dl
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
