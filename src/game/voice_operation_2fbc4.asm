bits 32

; Voice runtime operation at the original retail campaign entry 0x2fbc4; retain flags, record fields, and callback ordering.
voice_operation_2fbc4:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov esi, edx
    xor edx, edx
    mov dx, ax
    imul ecx, edx, 0xdd
    add ecx, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    test byte [ecx], 3
    je short .branch_4e
    mov word [ecx + 0x2c], si
    and esi, strict dword 0xffff
    mov eax, ecx
    mov ebx, esi
    call VOICE_OPERATION_2F9E8
    test byte [ecx + 2], 8
    je short .branch_4e
    mov ebx, esi
    xor edx, edx
    mov eax, ecx
    mov dx, word [ecx + 0x41]
    call VOICE_OPERATION_2F9E8
.branch_4e:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
