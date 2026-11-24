bits 32

; Voice runtime operation at the original retail campaign entry 0x30140; retain flags, record fields, and callback ordering.
voice_operation_30140:
    push ebp
    mov ebp, esp
    and al, 0x18
    mov byte [VOICE_RUNTIME_FLAG_1], al
    mov esp, ebp
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
