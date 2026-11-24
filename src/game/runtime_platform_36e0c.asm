bits 32

; Runtime platform operation at original retail campaign entry 0x36e0c; retain registers, port I/O, records, and error paths.
runtime_platform_36e0c:
    push ebp
    mov ebp, esp
    push edx
    push esi
    push edi
    sub esp, 4
    mov dword [ebp - 0x10], eax
    mov edi, ebx
    mov ebx, dword [ebp - 0x10]
    xor esi, esi
    pushfw
    cli
    mov si, word [ebx*8 + STATE_33E2]
    mov eax, esi
    call FUNCTION_36E00
    mov word [ebx*8 + STATE_33E8], dx
    mov dword [ebx*8 + STATE_33E4], eax
    mov ebx, edi
    mov eax, esi
    call FUNCTION_36DF4
    mov cl, byte [ebp - 0x10]
    mov bl, 1
    and cl, 7
    shl bl, cl
    mov edx, dword [ebp - 0x10]
    not bl
    cmp edx, 7
    jg short .branch_6d
    mov eax, 0x21
    call READ_PORT_BYTE
    xor edx, edx
    and eax, strict dword 0xff
    mov dl, bl
    and edx, eax
    mov eax, 0x21
    jmp short .branch_87
.branch_6d:
    mov eax, 0xa1
    call READ_PORT_BYTE
    xor edx, edx
    and eax, strict dword 0xff
    mov dl, bl
    and edx, eax
    mov eax, 0xa1
.branch_87:
    call WRITE_PORT_BYTE
    popfw
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop edx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
