bits 32

; Voice runtime operation at the original retail campaign entry 0x30038; retain flags, record fields, and callback ordering.
voice_operation_30038:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    mov esi, eax
    imul ecx, eax, 0xdd
    add ecx, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ah, byte [ecx + 2]
    mov dl, byte [ecx]
    and ah, 0xfd
    or dl, 4
    mov byte [ecx + 2], ah
    mov byte [ecx], dl
    xor edx, edx
    mov eax, esi
    mov dx, word [ecx + 8]
    xor ebx, ebx
    call VOICE_OPERATION_2FC68
    mov eax, ecx
    xor edx, edx
    mov bx, word [ecx + 0x2c]
    mov dx, si
    call VOICE_OPERATION_2F9E8
    test byte [ecx + 2], 8
    je short .branch_65
    mov eax, ecx
    xor ebx, ebx
    xor edx, edx
    mov bx, word [ecx + 0x2c]
    mov dx, word [ecx + 0x41]
    call VOICE_OPERATION_2F9E8
.branch_65:
    test byte [ecx], 8
    je short .branch_73
    cmp byte [VOICE_RUNTIME_FLAG_0], 0
    jne short .branch_7a
.branch_73:
    mov eax, esi
    call VOICE_OPERATION_2FF04
.branch_7a:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
