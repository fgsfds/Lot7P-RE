bits 32

; Runtime library operation at original retail campaign entry 0x37160; preserve callbacks, ports, register records, and shared returns.
runtime_platform_37160:
    push ebp
    mov ebp, esp
    push edx
    mov ah, 1
    xor edx, edx
    mov byte [STATE_37D0], ah
    mov dword [STATE_F5FAC], edx
    xor dl, dl
    xor eax, eax
    mov byte [STATE_F5DBC], dl
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
