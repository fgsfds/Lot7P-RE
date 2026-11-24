bits 32

; Voice support operation at original retail campaign entry 0x35a80; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35a80:
    push ebp
    mov ebp, esp
    push edx
    mov edx, eax
    and eax, strict dword 0x3ffff
    and edx, strict dword 0xfffc0000
    sar eax, 1
    or eax, edx
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    nop
