bits 32

; Return DOS IOCTL bit 7 as a normalized terminal-device boolean.
is_terminal:
    push ebx
    push ecx
    push edx
    mov bx, ax
    mov al, 0
    mov ah, 0x44
    int 0x21
    rcl edx, 1
    ror edx, 1
    test dl, 0x80
    setne al
    movzx eax, al
    pop edx
    pop ecx
    pop ebx
    ret
