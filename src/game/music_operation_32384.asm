bits 32

; Music engine operation at original retail campaign entry 0x32384; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_32384:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    xor ebx, ebx
    mov bx, word [eax + 0x18]
    mov ax, word [eax + 0x1c]
    sub edx, ebx
    and eax, strict dword 0xffff
    imul edx, eax
    mov ecx, edx
    sar edx, 0xa
    add edx, ebx
    and ecx, strict dword 0x3ff
    test edx, edx
    jge short .branch_2c
    xor edx, edx
.branch_2c:
    cmp edx, strict dword 0x80
    jl short .branch_3b
    mov eax, dword [STATE_36E4]
    jmp short .branch_6f
.branch_3b:
    mov eax, dword [edx*4 + STATE_34E8]
    mov ebx, dword [edx*4 + STATE_34EC]
    cmp edx, 0x5f
    jl short .branch_65
    sar eax, 5
    sub ebx, eax
    imul ebx, ecx
    sar ebx, 0xa
    add eax, ebx
    shl eax, 5
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_65:
    sub ebx, eax
    imul ecx, ebx
    sar ecx, 0xa
    add eax, ecx
.branch_6f:
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
