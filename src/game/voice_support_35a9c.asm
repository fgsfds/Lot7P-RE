bits 32

; Voice support operation at original retail campaign entry 0x35a9c; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35a9c:
    push ebp
    mov ebp, esp
    push ecx
    mov ecx, edx
    and ch, 0x1f
    and ecx, strict dword 0xffff
    and dh, 1
    sar ecx, 9
    and edx, strict dword 0xffff
    shl edx, 7
    and eax, strict dword 0xffff
    sar eax, 9
    and eax, 0x7f
    or eax, edx
    mov edx, eax
    xor eax, eax
    mov ax, cx
    mov ecx, eax
    xor eax, eax
    shl ecx, 0x10
    mov ax, dx
    add eax, ecx
    test bl, 1
    je short .branch_54
    mov edx, eax
    add eax, eax
    and edx, strict dword 0xc0000
    and eax, strict dword 0x3ffff
    or eax, edx
.branch_54:
    lea esp, [ebp - 4]
    pop ecx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
