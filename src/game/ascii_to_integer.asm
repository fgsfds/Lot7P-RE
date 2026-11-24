bits 32

; Parse signed decimal text through the runtime character-class table.
ascii_to_integer:
    push ebx
    push ecx
    push edx
.branch_3:
    mov dl, byte [eax]
    inc dl
    movzx edx, dl
    test byte [edx + CHARACTER_CLASS_TABLE], 2
    je short .branch_16
    inc eax
    jmp short .branch_3
.branch_16:
    mov cl, byte [eax]
    cmp cl, 0x2b
    je short .branch_22
    cmp cl, 0x2d
    jne short .branch_23
.branch_22:
    inc eax
.branch_23:
    xor ebx, ebx
.branch_25:
    mov dl, byte [eax]
    inc dl
    movzx edx, dl
    test byte [edx + CHARACTER_CLASS_TABLE], 0x20
    je short .branch_44
    imul ebx, ebx, 0xa
    xor edx, edx
    mov dl, byte [eax]
    add ebx, edx
    inc eax
    sub ebx, 0x30
    jmp short .branch_25
.branch_44:
    cmp cl, 0x2d
    jne short .branch_4b
    neg ebx
.branch_4b:
    mov eax, ebx
    pop edx
    pop ecx
    pop ebx
    ret
