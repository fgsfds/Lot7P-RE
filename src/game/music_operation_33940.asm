bits 32

; Music driver operation at original retail campaign entry 0x33940; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33940:
    push ebp
    mov ebp, esp
    push ebx
    mov ebx, eax
    lea eax, [edx*8]
    add eax, edx
    mov dword [nosplit eax*2 + STATE_F5B42], ebx
    lea esp, [ebp - 4]
    pop ebx
    pop ebp
    ret
