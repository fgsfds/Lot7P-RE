bits 32

; Runtime platform operation at original retail campaign entry 0x36cf8; retain registers, port I/O, records, and error paths.
runtime_platform_36cf8:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    shl eax, 4
    add eax, ebx
    mov ebx, STATE_F5F7C
    add ebx, eax
    pushfw
    cli
    xor eax, eax
    mov ax, word [ebx + 0xd]
    xor edx, edx
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [ebx + 7]
    call READ_PORT_BYTE
    mov ecx, eax
    xor eax, eax
    mov ax, word [ebx + 7]
    call READ_PORT_BYTE
    mov edx, eax
    popfw
    and edx, strict dword 0xff
    xor eax, eax
    shl edx, 8
    mov al, cl
    add eax, edx
    inc eax
    and eax, strict dword 0xffff
    cmp word [ebx + 0xf], 4
    jb short .branch_5e
    add eax, eax
.branch_5e:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
