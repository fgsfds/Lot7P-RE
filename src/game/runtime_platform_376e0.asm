bits 32

; Runtime library operation at original retail campaign entry 0x376e0; preserve callbacks, ports, register records, and shared returns.
runtime_platform_376e0:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov esi, STATE_3818
    mov edi, STATE_383C
    db 0x8b, 0xde ; mov ebx, esi (original register encoding)
.branch_11:
    db 0x3b, 0xdf ; cmp ebx, edi (original register encoding)
    je short .branch_21
    nop
    nop
    nop
    nop
    and byte [ebx], 1
    add ebx, 6
    jmp short .branch_11
.branch_21:
    mov eax, 0x100
    db 0x8b, 0xd7 ; mov edx, edi (original register encoding)
    db 0x8b, 0xde ; mov ebx, esi (original register encoding)
.branch_2a:
    db 0x3b, 0xdf ; cmp ebx, edi (original register encoding)
    je short .branch_48
    nop
    nop
    nop
    nop
    test byte [ebx], 2
    jne short .branch_43
    movzx ecx, byte [ebx + 1]
    db 0x3b, 0xc8 ; cmp ecx, eax (original register encoding)
    jae short .branch_43
    db 0x8b, 0xc1 ; mov eax, ecx (original register encoding)
    db 0x8b, 0xd3 ; mov edx, ebx (original register encoding)
.branch_43:
    add ebx, 6
    jmp short .branch_2a
.branch_48:
    db 0x3b, 0xd7 ; cmp edx, edi (original register encoding)
    je short .branch_63
    nop
    nop
    nop
    nop
    db 0x8b, 0xda ; mov ebx, edx (original register encoding)
    or byte [ebx], 2
    call dword [ebx + 2]
    cmp eax, 0
    jne short .branch_65
    nop
    nop
    nop
    nop
    jmp short .branch_21
.branch_63:
    db 0x33, 0xc0 ; xor eax, eax (original register encoding)
.branch_65:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
