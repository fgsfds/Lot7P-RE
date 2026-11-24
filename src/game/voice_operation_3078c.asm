bits 32

; Voice runtime operation at the original retail campaign entry 0x3078c; retain flags, record fields, and callback ordering.
voice_operation_3078c:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    mov ecx, eax
    mov esi, edx
    imul edx, eax, 0xdd
    add edx, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    cmp dword [edx + 0xc], 0
    jne short .branch_5b
    mov dword [edx + 0xc], ebx
    mov eax, dword [edx + 0x28]
    mov ebx, dword [edx + 0x24]
    mov dword [edx + 4], esi
    cmp eax, ebx
    jae short .branch_50
    xor ebx, ebx
    mov bx, word [edx + 0x30]
    lea eax, [ebx*4]
    add eax, ebx
    test byte [nosplit edx + eax*2 + 0x4b], 1
    jne short .branch_50
    mov eax, ecx
    call VOICE_OPERATION_30150
.branch_50:
    call VOICE_LEAVE_CRITICAL
    popfw
    xor eax, eax
    jmp short .branch_67
.branch_5b:
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, 1
.branch_67:
    lea esp, [ebp - 8]
    pop esi
    pop ecx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
