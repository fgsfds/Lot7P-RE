bits 32

; Voice support operation at original retail campaign entry 0x363ec; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_363ec:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ebx, eax
    mov cl, dl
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
    xor edx, edx
    mov ax, word [STATE_32EC]
    mov dl, cl
    call WRITE_PORT_BYTE
    call FUNCTION_35C22
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
