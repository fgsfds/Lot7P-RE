bits 32

; Read patch instrument/sample records and preserve file cleanup, allocation, and error paths.
load_patch_file:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, strict dword 0xbc
    mov esi, eax
    mov dword [ebp - 0x28], ebx
    mov dword [ebp - 0x30], ecx
    mov eax, dword [ebp + 0xc]
    xor ecx, ecx
    cmp cx, word [edx + 0x55]
    jb short .branch_22
    xor eax, eax
    jmp short .branch_4b
.branch_22:
    add eax, 0x49
    inc ecx
    mov dword [eax - 0x35], 0
    cmp cx, word [edx + 0x55]
    jb short .branch_22
    xor eax, eax
    jmp short .branch_4b
.branch_37:
    mov ecx, dword [ebp - 0x28]
    lea ebx, [eax*4]
    add ebx, ecx
    inc eax
    mov dword [ebx + 2], 0
.branch_4b:
    xor ebx, ebx
    mov bl, byte [edx + 0x97]
    cmp eax, ebx
    jb short .branch_37
    mov eax, dword [ebp - 0x28]
    mov word [eax], 0
    xor eax, eax
    mov al, byte [edx + 0x97]
    mov dword [ebp - 0x18], eax
    mov eax, dword [ebp - 0x28]
    mov word [eax + 0x1a], 0x400
    mov eax, esi
    call PATCH_FILE_OPEN
    mov esi, eax
    mov edi, eax
    test eax, eax
    jge short .branch_95
    neg edi
    mov eax, 0x10
    mov word [PATCH_FILE_ERROR], di
    jmp near .branch_460
.branch_95:
    cmp eax, -1
    jne short .branch_a8
    mov eax, 0x11
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_a8:
    mov edx, 0xc0
    xor ebx, ebx
    call FUNCTION_36DAC
    xor edx, edx
    mov dx, ax
    test edx, edx
    je short .branch_cf
    mov eax, esi
    call PATCH_FILE_CLOSE
    mov eax, edx
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_cf:
    mov dword [ebp - 0x34], edx
    mov dword [ebp - 0x20], edx
    jmp near .branch_442
.branch_da:
    mov ebx, 0x2f
    lea edx, [ebp - 0x64]
    mov eax, edi
    call PATCH_FILE_READ
    and eax, strict dword 0xffff
    cmp eax, 0x2f
    je short .branch_110
    mov eax, edi
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x28]
    call MUSIC_OPERATION_31654
    mov eax, 0xe
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_110:
    mov edx, dword [ebp - 0x20]
    mov ebx, dword [ebp - 0x28]
    add edx, edx
    mov ah, byte [ebp - 0x64]
    add edx, ebx
    test ah, ah
    je short .branch_153
    mov esi, dword [ebp - 0x34]
    dec esi
    lea eax, [esi*8]
    add eax, esi
    mov ebx, dword [ebp - 0x20]
    shl eax, 3
    shl ebx, 2
    add eax, esi
    mov esi, dword [ebp - 0x28]
    mov ecx, dword [ebp + 0xc]
    add ebx, esi
    add eax, ecx
    mov dword [ebx + 2], eax
    mov ax, word [edx + 0x10]
    mov word [edx + 0x12], ax
    jmp near .branch_434
.branch_153:
    mov al, byte [ebp - 0x5e]
    xor ecx, ecx
    mov esi, dword [ebp + 0xc]
    mov dword [ebp - 0xc], ecx
    mov word [edx + 0x12], ax
    jmp near .branch_423
.branch_167:
    mov ebx, 0x60
    lea edx, [ebp - 0xc4]
    mov eax, edi
    call PATCH_FILE_READ
    and eax, strict dword 0xffff
    cmp eax, 0x60
    je short .branch_1a0
    mov eax, edi
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x28]
    call MUSIC_OPERATION_31654
    mov eax, 0xe
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_1a0:
    cmp word [ebp - 0xc], 0
    jne short .branch_1b5
    mov eax, dword [ebp - 0x20]
    mov edx, dword [ebp - 0x28]
    shl eax, 2
    add eax, edx
    mov dword [eax + 2], esi
.branch_1b5:
    mov eax, dword [ebp - 0xb8]
    mov dword [esi], eax
    mov eax, dword [ebp - 0xb4]
    mov dword [esi + 4], eax
    mov al, byte [ebp - 0xbd]
    mov byte [esi + 0x34], al
    mov eax, dword [ebp - 0xae]
    mov dword [esi + 8], eax
    mov eax, dword [ebp - 0xaa]
    mov dword [esi + 0xc], eax
    mov eax, dword [ebp - 0xa6]
    mov dword [esi + 0x10], eax
    mov al, byte [ebp - 0xa0]
    mov byte [esi + 0x35], al
    mov eax, dword [ebp - 0x8c]
    mov word [esi + 0x18], ax
    mov eax, dword [ebp - 0x8a]
    mov word [esi + 0x1c], ax
    mov al, byte [ebp - 0x93]
    mov byte [esi + 0x42], al
    mov al, byte [ebp - 0x92]
    mov byte [esi + 0x43], al
    mov al, byte [ebp - 0x91]
    mov byte [esi + 0x44], al
    mov al, byte [ebp - 0x90]
    mov byte [esi + 0x45], al
    mov al, byte [ebp - 0x8f]
    mov byte [esi + 0x46], al
    mov al, byte [ebp - 0x8e]
    mov byte [esi + 0x47], al
    mov al, byte [ebp - 0x8d]
    mov byte [esi + 0x48], al
    mov eax, dword [ebp - 0xb0]
    mov word [esi + 0x1a], ax
    mov eax, dword [ebp - 0xbc]
    mov dword [esi + 0x30], eax
    xor eax, eax
    jmp short .branch_274
.branch_25d:
    inc eax
    mov bl, byte [eax + ebp - 0xa0]
    mov byte [esi + eax + 0x35], bl
    mov bl, byte [eax + ebp - 0x9a]
    mov byte [esi + eax + 0x3b], bl
.branch_274:
    cmp eax, 6
    jb short .branch_25d
    mov eax, dword [esi + 0x30]
    mov dl, byte [ebp + 0x10]
    mov dword [ebp - 0x10], eax
    test dl, 1
    je short .branch_291
    test byte [esi + 0x48], 1
    je short .branch_291
    shr eax, 1
    jmp short .branch_294
.branch_291:
    mov eax, dword [ebp - 0x10]
.branch_294:
    call FUNCTION_30B10
    mov dword [ebp - 0x2c], eax
    mov ebx, dword [ebp - 0x2c]
    test ebx, ebx
    jne short .branch_2c0
    mov eax, edi
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x28]
    call MUSIC_OPERATION_31654
    mov eax, 6
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_2c0:
    mov dword [esi + 0x14], ebx
.branch_2c3:
    mov ecx, dword [ebp - 0x10]
    test ecx, ecx
    je near .branch_3e0
    xor eax, eax
    mov ax, word [ebp + 8]
    cmp eax, ecx
    jbe short .branch_2da
    mov eax, ecx
.branch_2da:
    mov edx, dword [ebp - 0x30]
    mov ecx, eax
    xor eax, eax
    mov ebx, dword [ebp - 0x10]
    mov ax, cx
    mov edx, dword [edx]
    sub ebx, eax
    mov dword [ebp - 0x24], eax
    mov dword [ebp - 0x10], ebx
    xor ebx, ebx
    mov eax, edi
    mov bx, cx
    call PATCH_FILE_READ
    mov edx, dword [ebp - 0x24]
    and eax, strict dword 0xffff
    cmp eax, edx
    je short .branch_326
    mov eax, edi
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x28]
    call MUSIC_OPERATION_31654
    mov eax, 0xe
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_326:
    test byte [ebp + 0x10], 1
    je short .branch_36b
    test byte [esi + 0x48], 1
    je short .branch_36b
    xor ebx, ebx
    mov eax, 1
    mov dword [ebp - 0x14], ebx
    jmp short .branch_35f
.branch_33e:
    mov edx, dword [ebp - 0x30]
    mov edx, dword [edx]
    lea ebx, [edx + eax]
    mov dword [ebp - 0x24], ebx
    mov ebx, dword [ebp - 0x14]
    add ebx, edx
    mov edx, dword [ebp - 0x24]
    mov dl, byte [edx]
    mov byte [ebx], dl
    mov edx, dword [ebp - 0x14]
    add eax, 2
    inc edx
    mov dword [ebp - 0x14], edx
.branch_35f:
    xor edx, edx
    mov dx, cx
    cmp eax, edx
    jb short .branch_33e
    shr cx, 1
.branch_36b:
    call FUNCTION_36010
    mov edx, eax
    test eax, eax
    jne short .branch_3b0
    xor al, al
    test byte [ebp + 0x10], 1
    jne short .branch_386
    test byte [esi + 0x48], 1
    je short .branch_386
    mov al, 0x40
.branch_386:
    test byte [esi + 0x48], 2
    je short .branch_38e
    or al, 0x80
.branch_38e:
    push 1
    mov ebx, dword [ebp - 0x2c]
    xor edx, edx
    and eax, strict dword 0xff
    mov dx, cx
    mov ecx, eax
    mov eax, dword [ebp - 0x30]
    mov dword [ebp - 0x1c], edx
    call FUNCTION_35DCC
    mov edx, eax
    test eax, eax
    je short .branch_3ca
.branch_3b0:
    mov eax, edi
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x28]
    call MUSIC_OPERATION_31654
    mov eax, edx
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
.branch_3ca:
    call FUNCTION_36010
    mov edx, eax
    test eax, eax
    jne short .branch_3b0
    mov eax, dword [ebp - 0x1c]
    add dword [ebp - 0x2c], eax
    jmp near .branch_2c3
.branch_3e0:
    test byte [ebp + 0x10], 1
    je short .branch_40b
    test byte [esi + 0x48], 1
    je short .branch_40b
    mov ecx, dword [esi]
    shr ecx, 1
    mov eax, dword [esi + 4]
    mov dword [esi], ecx
    shr eax, 1
    mov edx, dword [esi + 0x30]
    mov dword [esi + 4], eax
    shr edx, 1
    mov cl, byte [esi + 0x48]
    mov dword [esi + 0x30], edx
    and cl, 0xfe
    mov byte [esi + 0x48], cl
.branch_40b:
    mov edx, dword [ebp - 0xc]
    mov eax, esi
    mov ebx, dword [ebp - 0x34]
    call FUNCTION_37010
    inc edx
    inc ebx
    add esi, 0x49
    mov dword [ebp - 0xc], edx
    mov dword [ebp - 0x34], ebx
.branch_423:
    xor ah, ah
    mov ebx, dword [ebp - 0xc]
    mov al, byte [ebp - 0x5e]
    cmp ax, bx
    ja near .branch_167
.branch_434:
    mov ecx, dword [ebp - 0x20]
    mov esi, dword [ebp - 0x34]
    inc ecx
    inc esi
    mov dword [ebp - 0x20], ecx
    mov dword [ebp - 0x34], esi
.branch_442:
    mov eax, dword [ebp - 0x20]
    cmp eax, dword [ebp - 0x18]
    jb near .branch_da
    mov eax, edi
    mov edx, dword [ebp - 0x28]
    call PATCH_FILE_CLOSE
    mov eax, dword [ebp - 0x18]
    mov word [edx], ax
    xor eax, eax
.branch_460:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
    lea eax, [byte eax + 0]
