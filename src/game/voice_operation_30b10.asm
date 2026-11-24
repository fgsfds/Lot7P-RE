bits 32

; Voice runtime operation at the original retail campaign entry 0x30b10; retain flags, record fields, and callback ordering.
voice_operation_30b10:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x24
    mov esi, eax
    lea esi, [eax + 0x1f]
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor edx, edx
    and esi, strict dword 0xffffe0
    mov dword [ebp - 0x18], edx
    add esi, 0x20
.branch_26:
    mov cl, byte [ebp - 0x18]
    xor edx, edx
    mov eax, 1
    mov dx, word [STATE_F558C]
    shl eax, cl
    test edx, eax
    je near .branch_10e
    mov ebx, dword [ebp - 0x18]
    shl ebx, 0x12
.branch_47:
    cmp ebx, -1
    je near .branch_10e
    lea edx, [ebp - 0x38]
    mov eax, ebx
    call VOICE_OPERATION_30A2C
    mov ah, byte [ebp - 0x2a]
    test ah, 1
    jne near .branch_106
    mov ecx, dword [ebp - 0x38]
    cmp esi, ecx
    ja near .branch_106
    mov dl, ah
    or dl, 1
    mov byte [ebp - 0x2a], dl
    mov edx, ecx
    sub edx, esi
    cmp edx, 0x40
    jae short .branch_9b
    lea edx, [ebp - 0x38]
    mov eax, ebx
    call VOICE_OPERATION_309F0
    call VOICE_LEAVE_CRITICAL
    popfw
    lea eax, [ebx + 0x20]
    jmp near .branch_127
.branch_9b:
    mov eax, dword [ebp - 0x34]
    mov dword [ebp - 0x20], ebx
    mov dword [ebp - 0x28], edx
    xor edx, edx
    mov dword [ebp - 0x24], eax
    mov word [ebp - 0x1c], dx
    lea eax, [ebx + esi]
    xor dh, dh
    mov dword [ebp - 0x34], eax
    mov byte [ebp - 0x1a], dh
    mov eax, ebx
    lea edx, [ebp - 0x38]
    mov dword [ebp - 0x38], esi
    call VOICE_OPERATION_309F0
    lea edx, [ebp - 0x28]
    mov eax, dword [ebp - 0x34]
    call VOICE_OPERATION_309F0
    mov esi, dword [ebp - 0x24]
    cmp esi, -1
    je short .branch_f2
    lea edx, [ebp - 0x28]
    mov eax, esi
    call VOICE_OPERATION_30A2C
    mov eax, dword [ebp - 0x34]
    lea edx, [ebp - 0x28]
    mov dword [ebp - 0x20], eax
    mov eax, esi
    call VOICE_OPERATION_309F0
.branch_f2:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea eax, [ebx + 0x20]
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_106:
    mov ebx, dword [ebp - 0x34]
    jmp near .branch_47
.branch_10e:
    mov edi, dword [ebp - 0x18]
    inc edi
    mov dword [ebp - 0x18], edi
    cmp edi, 4
    jl near .branch_26
    call VOICE_LEAVE_CRITICAL
    popfw
    xor eax, eax
.branch_127:
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
