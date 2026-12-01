bits 32

scan_parse_specifier:
    push ebx
    push ecx
    push ebp
    mov ebp, esp
    sub esp, 4
    or byte [edx + 0x10], 1
    and byte [edx + 0x10], 0xfb
    and byte [edx + 0x10], 0xf7
    and byte [edx + 0x10], 0xef
    and byte [edx + 0x10], 0xdf
    and byte [edx + 0x10], 0xbf
    and byte [edx + 0x10], 0x7f
    mov dword [edx + 0xc], 0xffffffff
    cmp byte [eax], 0x2a
    jne short .branch_24c
    inc eax
    and byte [edx + 0x10], 0xfe
.branch_24c:
    xor ebx, ebx
    mov bl, byte [eax]
    mov dword [ebp - 4], ebx
    mov bl, byte [ebp - 4]
    inc bl
    movzx ebx, bl
    test byte [ebx + CHARACTER_CLASS_TABLE], 0x20
    je short .branch_28d
    xor ebx, ebx
.branch_266:
    imul ebx, ebx, 0xa
    mov ecx, dword [ebp - 4]
    sub ecx, 0x30
    inc eax
    add ebx, ecx
    xor ecx, ecx
    mov cl, byte [eax]
    mov dword [ebp - 4], ecx
    mov cl, byte [ebp - 4]
    inc cl
    movzx ecx, cl
    test byte [ecx + CHARACTER_CLASS_TABLE], 0x20
    jne short .branch_266
    mov dword [edx + 0xc], ebx
.branch_28d:
    lea ebx, [eax + 1]
    cmp byte [eax], 0x4e
    jne short .branch_29d
    mov eax, ebx
    or byte [edx + 0x10], 8
    jmp short .branch_2a8
.branch_29d:
    cmp byte [eax], 0x46
    jne short .branch_2a8
    mov eax, ebx
    or byte [edx + 0x10], 4
.branch_2a8:
    mov cl, byte [eax]
    lea ebx, [eax + 1]
    cmp cl, 0x68
    jb short .branch_2c2
    jbe short .branch_2c9
    cmp cl, 0x6c
    jb short .branch_2de
    jbe short .branch_2d1
    cmp cl, 0x77
    je short .branch_2d1
    jmp short .branch_2de
.branch_2c2:
    cmp cl, 0x4c
    je short .branch_2d8
    jmp short .branch_2de
.branch_2c9:
    mov eax, ebx
    or byte [edx + 0x10], 0x10
    jmp short .branch_2de
.branch_2d1:
    inc eax
    or byte [edx + 0x10], 0x20
    jmp short .branch_2de
.branch_2d8:
    mov eax, ebx
    or byte [edx + 0x10], 0x40
.branch_2de:
    mov esp, ebp
    pop ebp
    pop ecx
    pop ebx
    ret
