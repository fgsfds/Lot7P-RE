bits 32

; Voice runtime operation at the original retail campaign entry 0x2fd88; retain flags, record fields, and callback ordering.
voice_operation_2fd88:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edi, eax
    imul esi, eax, 0xdd
    add esi, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ah, byte [esi]
    test ah, 3
    je near .branch_b4
    test ah, 8
    je short .branch_44
    call FUNCTION_360A4
    cmp byte [VOICE_RUNTIME_FLAG_0], 0
    je short .branch_44
    xor bl, bl
    mov byte [VOICE_RUNTIME_FLAG_0], bl
.branch_44:
    mov ebx, 0x50
    mov eax, edi
    mov byte [esi + 0x3f], 3
    xor edx, edx
    mov byte [esi + 0x3e], 3
    call UPDATE_VOICE_CONTROL
    xor edx, edx
    mov eax, esi
    mov dx, di
    call VOICE_OPERATION_2F9E8
    test byte [esi + 2], 8
    je short .branch_7e
    mov ebx, 0x50
    xor edx, edx
    mov eax, esi
    mov dx, word [esi + 0x41]
    call VOICE_OPERATION_2F9E8
.branch_7e:
    cmp dword [esi + 0xd9], 0
    je short .branch_97
    push ds
    mov edx, edi
    xor ecx, ecx
    xor ebx, ebx
    xor eax, eax
    call dword [esi + 0xd9]
    pop ds
.branch_97:
    mov eax, edi
    mov word [esi], 0
    call VOICE_HELPER_362FC
    test byte [esi + 2], 8
    je short .branch_b4
    mov eax, dword [esi + 0x3f]
    sar eax, 0x10
    call VOICE_HELPER_362FC
.branch_b4:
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
    lea eax, [byte eax + 0]
