bits 32

; Runtime platform operation at original retail campaign entry 0x36ea4; retain registers, port I/O, records, and error paths.
runtime_platform_36ea4:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    pushfw
    cli
    cmp ebx, 2
    je short .branch_5b
    mov cl, bl
    mov al, 1
    and cl, 7
    shl al, cl
    mov cl, al
    cmp ebx, 7
    jg short .branch_3c
    mov eax, 0x21
    call READ_PORT_BYTE
    xor edx, edx
    and eax, strict dword 0xff
    mov dl, cl
    or edx, eax
    mov eax, 0x21
    jmp short .branch_56
.branch_3c:
    mov eax, 0xa1
    call READ_PORT_BYTE
    xor edx, edx
    and eax, strict dword 0xff
    mov dl, cl
    or edx, eax
    mov eax, 0xa1
.branch_56:
    call WRITE_PORT_BYTE
.branch_5b:
    xor eax, eax
    mov cx, word [ebx*8 + STATE_33E8]
    mov ax, word [ebx*8 + STATE_33E2]
    mov ebx, dword [ebx*8 + STATE_33E4]
    call FUNCTION_36DF4
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
