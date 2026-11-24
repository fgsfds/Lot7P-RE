bits 32

; Shared runtime/library entry at retail campaign 0x2e250; retain register, stack, callback, and shared-exit contracts.
shared_library_2e250:
.branch_0:
    push ecx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 0x10
    mov esi, eax
    mov ecx, ebx
    mov eax, ds
    mov es, eax
    mov dword [ebx + 0xc], 0
    mov dword [ebp - 4], 1
    mov al, byte [ebx + 0x15]
    mov edi, esi
    cmp al, 0x69
    jb short .branch_3b
    jbe short .branch_77
    cmp al, 0x75
    jb short .branch_37
    jbe short .branch_47
    cmp al, 0x78
.branch_33:
    je short .branch_47
    jmp short .branch_81
.branch_37:
    cmp al, 0x6f
    jmp short .branch_33
.branch_3b:
    cmp al, 0x58
    jb short .branch_81
    jbe short .branch_47
    cmp al, 0x64
    je short .branch_77
    jmp short .branch_81
.branch_47:
    test byte [ecx + 0x14], 0x20
    je short .branch_57
    add dword [edx], 4
    mov eax, dword [edx]
    mov eax, dword [eax - 4]
    jmp short .branch_70
.branch_57:
    test byte [ecx + 0x14], 0x10
    je short .branch_68
    add dword [edx], 4
    mov eax, dword [edx]
    movzx eax, word [eax - 4]
    jmp short .branch_70
.branch_68:
    add dword [edx], 4
    mov eax, dword [edx]
    mov eax, dword [eax - 4]
.branch_70:
    mov dword [ebp - 0xc], eax
    and byte [ecx + 0x14], 0xf9
.branch_77:
    cmp dword [ecx + 8], -1
    je short .branch_81
    mov byte [ecx + 0x16], 0x20
.branch_81:
    mov al, byte [ecx + 0x15]
    mov dword [ebp - 8], 0xa
    cmp al, 0x65
    jb short .branch_e8
    jbe near .branch_157
    cmp al, 0x6f
    jb short .branch_d1
    jbe near .branch_16b
    cmp al, 0x73
    jb short .branch_c4
    jbe near .branch_1ec
    cmp al, 0x75
    jb near .branch_340
    jbe near .branch_280
    cmp al, 0x78
    je near .branch_25f
    jmp near .branch_340
.branch_c4:
    cmp al, 0x70
    je near .branch_2a3
    jmp near .branch_340
.branch_d1:
    cmp al, 0x67
    jb short .branch_12f
    jbe near .branch_157
    cmp al, 0x69
    je near .branch_1a8
    jmp near .branch_340
.branch_e8:
    cmp al, 0x50
    jb short .branch_11c
    jbe near .branch_2a3
    cmp al, 0x58
    jb short .branch_10f
    jbe near .branch_25f
    cmp al, 0x63
    jb near .branch_340
    jbe near .branch_320
    jmp near .branch_1a8
.branch_10f:
    cmp al, 0x53
    je near .branch_1ec
    jmp near .branch_340
.branch_11c:
    cmp al, 0x46
    jb short .branch_12b
    jbe short .branch_12f
    cmp al, 0x47
.branch_124:
    je short .branch_157
    jmp near .branch_340
.branch_12b:
    cmp al, 0x45
    jmp short .branch_124
.branch_12f:
    test byte [ecx + 0x14], 0x10
    je short .branch_157
    add dword [edx], 4
    mov eax, dword [edx]
    mov ebx, ecx
    mov edx, dword [eax - 4]
    mov eax, esi
    call FUNCTION_2E17C
    mov ebx, 0xffffffff
    mov eax, ds
    mov edx, ds
    mov es, eax
    mov eax, esi
    mov edi, esi
    jmp short .branch_19c
.branch_157:
    mov eax, esi
    mov ebx, ecx
    call FUNCTION_2E249
    mov ebx, 0xffffffff
    mov es, edx
    mov edi, eax
    jmp short .branch_19c
.branch_16b:
    mov ebx, 8
    test byte [ecx + 0x14], 1
    je short .branch_17a
    mov byte [esi], 0x30
    inc esi
.branch_17a:
    mov eax, dword [ebp - 0xc]
    mov edx, esi
    call FUNCTION_34A12
.branch_184:
    cmp dword [ecx + 8], 0
    jne short .branch_193
    cmp byte [esi], 0x30
    jne short .branch_193
    mov byte es:[edi], 0
.branch_193:
    mov ebx, 0xffffffff
    mov edx, es
    mov eax, edi
.branch_19c:
    call FUNCTION_2E0D3
.branch_1a1:
    mov edx, eax
    jmp near .branch_360
.branch_1a8:
    test byte [ecx + 0x14], 0x20
    je short .branch_1c2
    add dword [edx], 4
    mov ebx, dword [ebp - 8]
    mov eax, dword [edx]
    mov edx, esi
    mov eax, dword [eax - 4]
.branch_1bb:
    call FUNCTION_34A12
    jmp short .branch_184
.branch_1c2:
    test byte [ecx + 0x14], 0x10
    je short .branch_1d8
    add dword [edx], 4
    mov ebx, dword [ebp - 8]
    mov eax, dword [edx]
    mov edx, esi
    movsx eax, word [eax - 4]
    jmp short .branch_1bb
.branch_1d8:
    add dword [edx], 4
    mov ebx, dword [ebp - 8]
    mov eax, dword [edx]
    mov edx, esi
    mov eax, dword [eax - 4]
    call FUNCTION_2519D
    jmp short .branch_184
.branch_1ec:
    test byte [ecx + 0x14], 0x80
    je short .branch_1fc
    add dword [edx], 8
    mov edx, dword [edx]
    les edi, [edx - 8]
    jmp short .branch_20c
.branch_1fc:
    test byte [ecx + 0x14], 0x40
    add dword [edx], 4
    mov eax, dword [edx]
    mov edx, ds
    mov es, edx
    mov edi, dword [eax - 4]
.branch_20c:
    and byte [ecx + 0x14], 0xf9
    mov dword [ebp - 4], 0
    cmp byte [ecx + 0x15], 0x53
    jne short .branch_23c
    test byte [ecx + 0x14], 0x20
    je short .branch_231
    xor edx, edx
    db 0x66, 0x26, 0x8b, 0x17 ; mov dx, word es:[edi] (original prefix order)
    add edi, 2
    jmp near .branch_360
.branch_231:
    xor edx, edx
    mov dl, byte es:[edi]
    inc edi
    jmp near .branch_360
.branch_23c:
    test byte [ecx + 0x14], 0x20
    je short .branch_253
    mov edx, es
    mov eax, edi
    mov ebx, dword [ecx + 8]
    call FUNCTION_2E0F5
    jmp near .branch_1a1
.branch_253:
    mov edx, es
    mov eax, edi
    mov ebx, dword [ecx + 8]
    jmp near .branch_19c
.branch_25f:
    test byte [ecx + 0x14], 1
    je short .branch_279
    cmp dword [ebp - 0xc], 0
    je short .branch_279
    mov byte [ecx + 0x17], 0x30
    mov al, byte [ecx + 0x15]
    mov byte [ecx + 0x18], al
    mov byte [ecx + 0x19], 0
.branch_279:
    mov dword [ebp - 8], 0x10
.branch_280:
    mov eax, dword [ebp - 0xc]
    mov ebx, dword [ebp - 8]
    mov edx, esi
    call FUNCTION_349C3
    cmp byte [ecx + 0x15], 0x58
    jne near .branch_184
    mov eax, esi
    call FUNCTION_2E636
    jmp near .branch_184
.branch_2a3:
    cmp dword [ecx + 4], 0
    jne short .branch_2bf
    test byte [ecx + 0x14], 0x80
    je short .branch_2b8
    mov dword [ecx + 4], 0xd
    jmp short .branch_2bf
.branch_2b8:
    mov dword [ecx + 4], 8
.branch_2bf:
    and byte [ecx + 0x14], 0xf9
    add dword [edx], 4
    mov eax, dword [edx]
    mov eax, dword [eax - 4]
    mov dword [ebp - 0x10], eax
    test byte [ecx + 0x14], 0x80
    je short .branch_2fe
    add dword [edx], 4
    mov eax, dword [edx]
    mov ebx, 4
    mov eax, dword [eax - 4]
    mov edx, esi
    and eax, strict dword 0xffff
    call FUNCTION_2E116
    mov eax, dword [ebp - 0x10]
    mov ebx, 8
    lea edx, [esi + 5]
    mov byte [esi + 4], 0x3a
    jmp short .branch_305
.branch_2fe:
    mov ebx, 8
    mov edx, esi
.branch_305:
    call FUNCTION_2E116
    cmp byte [ecx + 0x15], 0x50
    jne near .branch_193
    mov eax, esi
    call FUNCTION_2E636
    jmp near .branch_193
.branch_320:
    add dword [edx], 4
    mov eax, dword [edx]
    mov al, byte [eax - 4]
    mov byte [esi], al
    xor eax, eax
    mov byte [esi + 1], al
    mov edx, 1
    mov dword [ecx + 8], 1
    mov dword [ebp - 4], eax
    jmp short .branch_35c
.branch_340:
    xor edx, edx
    mov dword [ecx + 4], edx
    mov al, byte [ecx + 0x15]
    mov byte [esi], al
    mov byte [esi + 1], dl
    mov dword [ebp - 4], edx
    mov dword [ecx + 8], 1
    mov edx, 1
.branch_35c:
    and byte [ecx + 0x14], 0xf9
.branch_360:
    cmp dword [ebp - 4], 0
    je short .branch_3a0
    cmp byte es:[edi], 0x2d
    jne short .branch_374
    dec edx
    mov byte [ecx + 0x17], 0x2d
    inc edi
    jmp short .branch_38a
.branch_374:
    test byte [ecx + 0x14], 2
    je short .branch_380
    mov byte [ecx + 0x17], 0x20
    jmp short .branch_38a
.branch_380:
    test byte [ecx + 0x14], 4
    je short .branch_38e
    mov byte [ecx + 0x17], 0x2b
.branch_38a:
    mov byte [ecx + 0x18], 0
.branch_38e:
    cmp edx, dword [ecx + 8]
    jle short .branch_398
    mov dword [ecx + 8], edx
    jmp short .branch_3a0
.branch_398:
    mov esi, dword [ecx + 8]
    sub esi, edx
    mov dword [ecx + 0xc], esi
.branch_3a0:
    cmp byte [ecx + 0x16], 0x2a
    jne short .branch_3ae
    mov byte [ecx + 0x17], 0
    and byte [ecx + 0x14], 0xf9
.branch_3ae:
    cmp dword [ecx + 8], -1
    je short .branch_3b9
    cmp edx, dword [ecx + 8]
    jge short .branch_3c2
.branch_3b9:
    cmp byte [ecx + 0x15], 0x63
    je short .branch_3c2
    mov dword [ecx + 8], edx
.branch_3c2:
    mov ebx, 0xffffffff
    lea eax, [ecx + 0x17]
    mov edx, ds
    call FUNCTION_2E0D3
    add eax, dword [ecx + 8]
    add eax, dword [ecx + 0xc]
    mov edx, es
    sub dword [ecx + 4], eax
    mov eax, edi
    mov esp, ebp
    pop ebp
    pop es
    pop edi
    pop esi
    pop ecx
    ret
