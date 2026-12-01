bits 32

scan_skip_whitespace:
    push ebx
    push ecx
    push edx
    mov ebx, eax
    xor ecx, ecx
.branch_2eb:
    mov eax, ebx
    call dword [ebx]
    mov edx, eax
    inc al
    movzx eax, al
    test byte [eax + CHARACTER_CLASS_TABLE], 2
    je short .branch_302
    inc ecx
    jmp short .branch_2eb
.branch_302:
    test byte [ebx + 0x10], 2
    jne short .branch_30f
    mov eax, edx
    mov edx, ebx
    call dword [ebx + 4]
.branch_30f:
    mov eax, ecx
    pop edx
    pop ecx
    pop ebx
    ret
