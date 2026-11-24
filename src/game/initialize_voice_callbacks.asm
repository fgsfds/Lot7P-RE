bits 32

; Clear voice callback slots and their associated runtime state.
initialize_voice_callbacks:
    push ebp
    mov ebp, esp
    push edx
    xor edx, edx
    mov dword [STATE_32FC], edx
    mov dword [STATE_3300], edx
    mov dword [STATE_3304], edx
    mov dword [STATE_3308], edx
    mov dword [STATE_330C], edx
    mov dword [STATE_3310], edx
    mov dword [STATE_3314], edx
    mov dword [STATE_3318], edx
    mov dword [STATE_331C], edx
    mov dword [STATE_3320], edx
    mov dword [STATE_3324], edx
    mov dword [STATE_F5DBC], edx
    mov dword [STATE_32F8], edx
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
