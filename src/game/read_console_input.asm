bits 32

; Consume the console lookahead value or read and echo a DOS console byte.
read_console_input:
    mov eax, dword [CONSOLE_LOOKAHEAD]
    mov dword [CONSOLE_LOOKAHEAD], 0
    test eax, eax
    jne short .done
    mov ah, 1
    int 0x21
    movzx eax, al
.done:
    ret
