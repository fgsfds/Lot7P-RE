bits 32

; Voice support operation at original retail campaign entry 0x36370; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_36370:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov ebx, eax
    pushfw
    cli
    call FUNCTION_35BFB
    xor eax, eax
    mov edx, 0x43
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ebx
    mov ax, word [STATE_32E8]
    call FUNCTION_25F7E
    xor eax, eax
    mov edx, 0x44
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    mov eax, ebx
    shr eax, 0x10
    xor edx, edx
    and eax, strict dword 0xff
    mov dl, al
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32EC]
    call FUNCTION_23650
    mov ebx, eax
    call FUNCTION_35C22
    popfw
    mov al, bl
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
