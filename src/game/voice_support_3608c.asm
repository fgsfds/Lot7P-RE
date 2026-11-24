bits 32

; Voice support operation at original retail campaign entry 0x3608c; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_3608c:
    push ebp
    mov ebp, esp
    cmp dword [STATE_336C], 0
    sete al
    and eax, strict dword 0xff
    mov esp, ebp
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
