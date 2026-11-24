bits 32

; Music driver operation at original retail campaign entry 0x33810; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33810:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x14
    mov edx, eax
    pushfw
    cli
    mov ebx, MUSIC_CHANNELS
    call VOICE_ENTER_CRITICAL
    mov dword [ebp - 0x1c], ebx
    xor ebx, ebx
    jmp short .branch_76
.branch_21:
    mov eax, dword [ebp - 0x1c]
    test byte [eax + 0x13], 1
    je short .branch_6c
    movsx eax, word [edx]
    mov dword [ebp - 0x28], eax
    xor eax, eax
    jmp short .branch_5b
.branch_34:
    mov ecx, dword [nosplit edx + eax*2 + 0x10]
    mov esi, dword [edx + eax*4 + 2]
    sar ecx, 0x10
.branch_3f:
    mov dword [ebp - 0x20], esi
    test ecx, ecx
    je short .branch_56
    mov edi, dword [ebp - 0x1c]
    mov esi, dword [ebp - 0x20]
    cmp esi, dword [edi]
    je short .branch_56
    add esi, 0x49
    dec ecx
    jmp short .branch_3f
.branch_56:
    test ecx, ecx
    jne short .branch_60
    inc eax
.branch_5b:
    cmp eax, dword [ebp - 0x28]
    jl short .branch_34
.branch_60:
    cmp eax, dword [ebp - 0x28]
    je short .branch_6c
    mov eax, ebx
    call MUSIC_OPERATION_323FC
.branch_6c:
    mov esi, dword [ebp - 0x1c]
    add esi, 0x21
    inc ebx
    mov dword [ebp - 0x1c], esi
.branch_76:
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    cmp ebx, eax
    jb short .branch_21
    mov ecx, MUSIC_CHANNELS
    xor ebx, ebx
    jmp short .branch_db
.branch_8b:
    test byte [ecx + 0x13], 1
    je short .branch_d7
    movsx eax, word [edx]
    mov dword [ebp - 0x24], eax
    xor eax, eax
    jmp short .branch_c6
.branch_9b:
    mov esi, dword [nosplit edx + eax*2 + 0x10]
    sar esi, 0x10
    mov dword [ebp - 0x18], esi
    mov esi, dword [edx + eax*4 + 2]
.branch_a9:
    cmp dword [ebp - 0x18], 0
    je short .branch_bf
    cmp esi, dword [ecx]
    je short .branch_bf
    mov edi, dword [ebp - 0x18]
    dec edi
    add esi, 0x49
    mov dword [ebp - 0x18], edi
    jmp short .branch_a9
.branch_bf:
    cmp dword [ebp - 0x18], 0
    jne short .branch_cb
    inc eax
.branch_c6:
    cmp eax, dword [ebp - 0x24]
    jl short .branch_9b
.branch_cb:
    cmp eax, dword [ebp - 0x24]
    je short .branch_d7
    mov eax, ebx
    call MUSIC_OPERATION_32630
.branch_d7:
    inc ebx
    add ecx, 0x21
.branch_db:
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    cmp ebx, eax
    jb short .branch_8b
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
