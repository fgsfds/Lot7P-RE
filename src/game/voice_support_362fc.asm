bits 32

; Voice support operation at original retail campaign entry 0x362fc; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_362fc:
    push ebp
    mov ebp, esp
    push ecx
    push edx
    mov ecx, eax
    pushfw
    cli
    call FUNCTION_35BFB
    mov eax, 1
    shl eax, cl
    mov ecx, eax
    mov edx, dword [STATE_F5F6C]
    not ecx
    and edx, ecx
    mov dword [STATE_F5F6C], edx
    call FUNCTION_35C22
    popfw
    lea esp, [ebp - 8]
    pop edx
    pop ecx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
