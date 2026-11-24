bits 32

; Voice runtime operation at the original retail campaign entry 0x2fc24; retain flags, record fields, and callback ordering.
voice_operation_2fc24:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    xor ebx, ebx
    mov bx, ax
    imul ecx, ebx, 0xdd
    add ecx, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    test byte [ecx], 3
    je short .branch_36
    test byte [ecx + 2], 8
    jne short .branch_36
    and edx, strict dword 0xffff
    mov eax, ebx
    call VOICE_OPERATION_2F990
.branch_36:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
