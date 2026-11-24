bits 32

; Voice runtime operation at the original retail campaign entry 0x2f990; retain flags, record fields, and callback ordering.
voice_operation_2f990:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ecx, eax
    mov ebx, edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_SELECT_PORT]
    mov dx, cx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0xc
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    mov dx, bx
    call WRITE_PORT_BYTE
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
