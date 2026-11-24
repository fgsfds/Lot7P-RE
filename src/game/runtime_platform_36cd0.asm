bits 32

; Runtime platform operation at original retail campaign entry 0x36cd0; retain registers, port I/O, records, and error paths.
runtime_platform_36cd0:
    push ebp
    mov ebp, esp
    push edx
    mov edx, eax
    shl eax, 4
    add eax, edx
    add eax, strict dword STATE_F5F7C
    xor edx, edx
    mov dl, byte [eax]
    mov ax, word [eax + 9]
    and eax, strict dword 0xffff
    call WRITE_PORT_BYTE
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
