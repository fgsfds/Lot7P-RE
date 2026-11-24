bits 32

; Music driver operation at original retail campaign entry 0x33f20; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33f20:
    push ebp
    mov ebp, esp
    push edx
    xor eax, eax
    mov edx, 0x41
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x45
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, 0x49
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [STATE_32D6]
    call FUNCTION_23650
    xor eax, eax
    mov edx, 0x41
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    xor eax, eax
    mov edx, 0x49
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    xor eax, eax
    mov edx, 0x8f
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
.branch_c6:
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    inc edx
    call FUNCTION_23650
    cmp edx, 0x20
    jl short .branch_c6
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    nop
