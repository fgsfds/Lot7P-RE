bits 32

; Voice runtime operation at the original retail campaign entry 0x30a2c; retain flags, record fields, and callback ordering.
voice_operation_30a2c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ecx, edx
    xor edx, edx
    jmp short .branch_22
.branch_15:
    mov eax, ebx
    call VOICE_HELPER_36370
    inc ecx
    inc edx
    inc ebx
    mov byte [ecx - 1], al
.branch_22:
    cmp edx, 0xf
    jb short .branch_15
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
