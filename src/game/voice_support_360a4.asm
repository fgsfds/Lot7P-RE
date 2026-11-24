bits 32

; Voice support operation at original retail campaign entry 0x360a4; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_360a4:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    pushfw
    cli
    cmp dword [STATE_336C], 0
    je near .branch_8c
    xor ebx, ebx
    mov dword [STATE_336C], ebx
    mov dx, word [STATE_F5DDD]
    test dl, 1
    je short .branch_2d
    xor eax, eax
    jmp short .branch_32
.branch_2d:
    mov eax, 1
.branch_32:
    call FUNCTION_36CD0
    and byte [STATE_F5DDC], 0xde
    xor eax, eax
    mov edx, 0x41
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DDC]
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x49
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DDC]
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
.branch_8c:
    popfw
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
