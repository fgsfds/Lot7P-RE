bits 32

; Convert EAX nibble to an ASCII hexadecimal digit.
hex_digit:
    add eax, 0x30
    cmp eax, 0x39
    jle short .done
    add eax, 0x27
.done:
    ret
