bits 32

; Voice runtime operation at the original retail campaign entry 0x2fd44; retain flags, record fields, and callback ordering.
voice_operation_2fd44:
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
    je short .branch_34
    mov word [ecx + 8], dx
    and edx, strict dword 0xffff
    mov eax, ebx
    call VOICE_OPERATION_2FC68
.branch_34:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
