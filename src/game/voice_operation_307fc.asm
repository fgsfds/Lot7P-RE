bits 32

; Voice runtime operation at the original retail campaign entry 0x307fc; retain flags, record fields, and callback ordering.
voice_operation_307fc:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 0x20
    mov esi, eax
    mov dword [ebp - 0x18], edx
    mov dword [ebp - 0x10], ebx
    mov edi, ecx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor edx, edx
    xor eax, eax
    mov word [ebp - 0xc], dx
    mov ax, si
    mov edx, CODE_2FD88
    mov dword [ebp - 0x14], eax
    call VOICE_HELPER_3618C
    mov esi, eax
    mov ecx, eax
    cmp eax, -1
    jne short .branch_49
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, esi
    jmp near .branch_1c8
.branch_49:
    imul ebx, eax, 0xdd
    mov ah, byte [ebp + 0x14]
    add ebx, strict dword VOICE_RECORDS
    test ah, 8
    je short .branch_96
    mov edx, CODE_2FD88
    mov eax, dword [ebp - 0x14]
    call VOICE_HELPER_3618C
    mov word [ebx + 0x41], ax
    mov eax, dword [ebx + 0x3f]
    sar eax, 0x10
    cmp eax, -1
    jne short .branch_96
    mov eax, esi
    call VOICE_HELPER_362FC
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, dword [ebx + 0x3f]
    sar eax, 0x10
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0x18
.branch_96:
    mov word [ebx], 2
    mov dword [ebx + 0xc], 0
    mov al, byte [ebp + 0x14]
    mov dword [ebx + 4], 0
    mov byte [ebx + 2], al
    test al, 4
    je short .branch_b7
    or byte [ebp - 0xc], 0x80
.branch_b7:
    mov al, byte [ebp - 0xc]
    lea edx, [ebp - 0x28]
    mov byte [ebx + 3], al
    lea eax, [edi - 0x20]
    mov dword [ebx + 0x10], 0
    call VOICE_OPERATION_30A2C
    mov dword [ebx + 0x18], edi
    mov eax, dword [ebp - 0x28]
    sub eax, 0x40
    mov dword [ebx + 0x24], eax
    test byte [ebp + 0x14], 8
    je short .branch_ef
    mov edx, dword [ebx + 0x24]
    shr edx, 1
    mov dword [ebx + 0x24], edx
    lea eax, [edx + 0x20]
    mov dword [ebx + 0x3a], eax
.branch_ef:
    mov eax, dword [ebx + 0x24]
    shr eax, 1
    mov byte [ebx + 0x3f], 3
    lea edx, [edi + eax]
    mov eax, dword [ebx + 0x24]
    mov dword [ebx + 0x20], edx
    add edi, eax
    mov eax, dword [ebp + 8]
    mov word [ebx + 0x2c], ax
    mov ah, byte [ebp + 0x14]
    mov dword [ebx + 0x1c], edi
    test ah, 1
    je short .branch_11b
    mov byte [ebx + 0x3e], 0
    jmp short .branch_11f
.branch_11b:
    mov byte [ebx + 0x3e], 4
.branch_11f:
    mov eax, dword [ebp + 0x1c]
    xor edx, edx
    mov dword [ebx + 0xd9], eax
    mov eax, dword [ebp + 0x10]
    mov dx, ax
    mov word [ebx + 8], ax
    mov eax, edx
    sar edx, 0x1f
    shl edx, 7
    db 0x1b, 0xc2 ; sbb eax, edx (original register encoding)
    sar eax, 7
    mov dl, byte [ebx + 2]
    mov word [ebx + 0xa], ax
    test dl, 8
    je short .branch_155
    mov esi, eax
    add esi, eax
    mov word [ebx + 0xa], si
.branch_155:
    test byte [ebx + 2], 1
    jne short .branch_165
    mov di, word [ebx + 0xa]
    add edi, edi
    mov word [ebx + 0xa], di
.branch_165:
    mov eax, ecx
    call VOICE_OPERATION_2FE50
    xor edx, edx
    mov eax, ecx
    mov dx, word [ebx + 8]
    call VOICE_OPERATION_2FC68
    mov eax, dword [ebp + 0x18]
    mov dword [ebx + 0x14], eax
    test byte [ebx + 2], 8
    je short .branch_19e
    xor eax, eax
    xor edx, edx
    mov ax, cx
    call VOICE_OPERATION_2F990
    xor eax, eax
    mov edx, 0xf
    mov ax, word [ebx + 0x41]
    jmp short .branch_1a9
.branch_19e:
    xor edx, edx
    xor eax, eax
    mov dx, word [ebp + 0xc]
    mov ax, cx
.branch_1a9:
    call VOICE_OPERATION_2F990
    mov ebx, dword [ebp - 0x10]
    test ebx, ebx
    je short .branch_1bf
    mov edx, dword [ebp - 0x18]
    mov eax, ecx
    call VOICE_OPERATION_3078C
.branch_1bf:
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, ecx
.branch_1c8:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0x18
