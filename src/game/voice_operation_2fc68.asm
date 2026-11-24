bits 32

; Voice runtime operation at the original retail campaign entry 0x2fc68; retain flags, record fields, and callback ordering.
voice_operation_2fc68:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov ebx, eax
    imul ecx, eax, 0xdd
    add ecx, strict dword VOICE_RECORDS
    xor eax, eax
    mov ax, word [VOICE_COUNT]
    mov ax, word [nosplit eax*2 + STATE_3328]
    mov esi, eax
    and esi, strict dword 0xffff
    mov eax, edx
    sar esi, 1
    shl eax, 9
    xor edx, edx
    add eax, esi
    mov dx, word [VOICE_COUNT]
    xor esi, esi
    mov si, word [nosplit edx*2 + STATE_3328]
    xor edx, edx
    div esi
    and eax, strict dword 0xffff
    add eax, eax
    mov esi, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor eax, eax
    mov edx, ebx
    mov ax, word [VOICE_SELECT_PORT]
    xor ebx, ebx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 1
    mov ax, word [VOICE_REGISTER_PORT]
    mov bx, si
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ebx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    test byte [ecx + 2], 8
    je short .branch_cc
    xor eax, eax
    mov edx, dword [ecx + 0x3f]
    mov ax, word [VOICE_SELECT_PORT]
    sar edx, 0x10
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 1
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ebx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
.branch_cc:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
