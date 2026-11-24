bits 32

; Voice runtime operation at the original retail campaign entry 0x30c44; retain flags, record fields, and callback ordering.
voice_operation_30c44:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push edi
    sub esp, 0x30
    mov ebx, eax
    lea ebx, [eax - 0x20]
    lea edx, [ebp - 0x20]
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, ebx
    call VOICE_OPERATION_30A2C
    cmp dword [ebp - 0x18], -1
    je short .branch_7b
    lea edx, [ebp - 0x40]
    mov eax, dword [ebp - 0x18]
    call VOICE_OPERATION_30A2C
    test byte [ebp - 0x32], 1
    jne short .branch_7b
    mov eax, dword [ebp - 0x20]
    mov ecx, dword [ebp - 0x40]
    mov ebx, dword [ebp - 0x18]
    add ecx, eax
    mov eax, dword [ebp - 0x1c]
    mov dword [ebp - 0x40], ecx
    mov dword [ebp - 0x3c], eax
    cmp eax, -1
    je short .branch_67
    lea edx, [ebp - 0x30]
    call VOICE_OPERATION_30A2C
    lea edx, [ebp - 0x30]
    mov eax, dword [ebp - 0x3c]
    mov dword [ebp - 0x28], ebx
    call VOICE_OPERATION_309F0
.branch_67:
    lea edx, [ebp - 0x40]
    mov eax, ebx
    call VOICE_OPERATION_309F0
    lea edx, [ebp - 0x20]
    mov eax, ebx
    call VOICE_OPERATION_30A2C
.branch_7b:
    mov edi, dword [ebp - 0x1c]
    cmp edi, -1
    je short .branch_bf
    lea edx, [ebp - 0x30]
    mov eax, edi
    call VOICE_OPERATION_30A2C
    test byte [ebp - 0x22], 1
    jne short .branch_bf
    mov eax, dword [ebp - 0x30]
    mov edx, dword [ebp - 0x20]
    add edx, eax
    mov eax, dword [ebp - 0x2c]
    mov dword [ebp - 0x20], edx
    mov dword [ebp - 0x1c], eax
    cmp eax, -1
    je short .branch_bf
    lea edx, [ebp - 0x30]
    call VOICE_OPERATION_30A2C
    lea edx, [ebp - 0x30]
    mov eax, dword [ebp - 0x1c]
    mov dword [ebp - 0x28], ebx
    call VOICE_OPERATION_309F0
.branch_bf:
    mov dh, byte [ebp - 0x12]
    and dh, 0xfe
    mov eax, ebx
    mov byte [ebp - 0x12], dh
    lea edx, [ebp - 0x20]
    call VOICE_OPERATION_309F0
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
