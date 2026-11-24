bits 32

; Runtime library operation at original retail campaign entry 0x3730c; preserve callbacks, ports, register records, and shared returns.
runtime_platform_3730c:
    push ebp
    mov ebp, esp
    push edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, 1
    xor edx, edx
    call FUNCTION_35684
    mov ah, byte [STATE_F5DBC]
    mov dl, byte [STATE_F5FAC]
    and ah, 0xfb
    and dl, 0xfe
    mov byte [STATE_F5DBC], ah
    mov byte [STATE_F5FAC], dl
    xor eax, eax
    mov edx, 0x45
    mov ax, word [STATE_32E6]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, byte [STATE_F5DBC]
    mov ax, word [STATE_32EA]
    call WRITE_PORT_BYTE
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
