bits 32

; Voice runtime operation at the original retail campaign entry 0x30624; retain flags, record fields, and callback ordering.
voice_interrupt_callback:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x14
    mov edi, eax
    imul esi, eax, 0xdd
    add esi, strict dword VOICE_RECORDS
    mov al, byte [esi]
    and al, 3
    mov byte [ebp - 0x18], al
    je near .branch_159
    mov ax, word [esi + 0x2e]
    mov dword [ebp - 0x24], eax
    mov ax, word [esi + 0x30]
    mov dword [ebp - 0x28], eax
.branch_34:
    mov eax, dword [ebp - 0x24]
    inc eax
    mov dword [ebp - 0x20], eax
    cmp ax, strict word 0xf
    jne short .branch_46
    xor ebx, ebx
    mov dword [ebp - 0x20], ebx
.branch_46:
    xor edx, edx
    mov dx, word [ebp - 0x24]
    lea eax, [edx*4]
    add eax, edx
    mov dl, byte [nosplit esi + eax*2 + 0x4b]
    mov byte [ebp - 0x1c], dl
    mov eax, dword [nosplit esi + eax*2 + 0x47]
    sub dword [esi + 0x28], eax
    test byte [esi + 2], 8
    je short .branch_6b
    add eax, eax
.branch_6b:
    xor edx, edx
    mov ebx, dword [esi + 0x10]
    mov dx, word [ebp - 0x24]
    add ebx, eax
    lea eax, [edx*4]
    add eax, edx
    mov dword [esi + 0x10], ebx
    mov byte [nosplit esi + eax*2 + 0x4b], 0
    mov eax, dword [ebp - 0x20]
    mov dh, byte [ebp - 0x1c]
    mov dword [ebp - 0x24], eax
    mov word [esi + 0x2e], ax
    test dh, 2
    je short .branch_bf
    cmp dword [esi + 0xd9], 0
    je short .branch_bf
    push ds
    mov eax, 2
    mov edx, edi
    xor ecx, ecx
    xor ebx, ebx
    call dword [esi + 0xd9]
    pop ds
    cmp word [esi], 0
    je near .branch_159
.branch_bf:
    test byte [ebp - 0x1c], 4
    jne short .branch_d2
    mov eax, dword [ebp - 0x20]
    cmp ax, word [ebp - 0x28]
    jne near .branch_34
.branch_d2:
    test byte [ebp - 0x1c], 4
    je short .branch_fb
    mov eax, dword [ebp - 0x20]
    cmp ax, word [ebp - 0x28]
    je short .branch_fb
    xor edx, edx
    mov dx, word [ebp - 0x24]
    lea eax, [edx*4]
    add eax, edx
    test byte [nosplit esi + eax*2 + 0x4b], 1
    je short .branch_fb
    mov al, 1
    jmp short .branch_fd
.branch_fb:
    xor al, al
.branch_fd:
    mov bl, al
    mov byte [esi + 0x40], 1
    test al, al
    jne short .branch_124
    mov ch, byte [esi]
    and ch, 0xfc
    mov al, ch
    or al, 2
    mov byte [esi], al
    mov ah, byte [esi + 0x3e]
    or ah, 3
    xor edx, edx
    mov byte [esi + 0x3e], ah
    mov eax, edi
    call UPDATE_VOICE_CONTROL
.branch_124:
    test byte [esi], 0x18
    jne short .branch_138
    mov eax, edi
    call VOICE_OPERATION_30448
    test eax, eax
    jne short .branch_138
    test bl, bl
    je short .branch_14c
.branch_138:
    cmp byte [esi + 0x40], 0
    je short .branch_145
    mov eax, edi
    call VOICE_OPERATION_2FF04
.branch_145:
    mov eax, 1
    jmp short .branch_15b
.branch_14c:
    cmp byte [ebp - 0x18], 1
    jne short .branch_145
    mov eax, edi
    call VOICE_OPERATION_2FD88
.branch_159:
    xor eax, eax
.branch_15b:
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
