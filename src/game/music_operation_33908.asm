bits 32

; Music driver operation at original retail campaign entry 0x33908; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33908:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov ebx, eax
    mov eax, MUSIC_NOTE_RECORDS
    xor edx, edx
    cmp edx, 0x20
    jl short .branch_1a
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
.branch_1a:
    cmp ebx, dword [eax + 6]
    jne short .branch_26
    mov dword [eax + 6], 0
.branch_26:
    inc edx
    add eax, 0x12
    cmp edx, 0x20
    jl short .branch_1a
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
