bits 32

; Music driver operation at original retail campaign entry 0x33b68; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33b68:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    push edi
    mov ecx, eax
    mov eax, ebx
    cmp edx, 0x2b
    jb near .branch_91
    jbe near .branch_2a2
    lea ebx, [ecx*4]
    cmp edx, 0x64
    jb short .branch_64
    jbe near .branch_22e
    cmp edx, 0x78
    jb short .branch_56
    jbe near .branch_29b
    cmp edx, 0x79
    jbe near .branch_24a
    cmp edx, 0x7b
    jb near .branch_2a2
    cmp edx, 0x7f
    jbe near .branch_29b
    jmp near .branch_2a2
.branch_56:
    cmp edx, 0x65
    je near .branch_23c
    jmp near .branch_2a2
.branch_64:
    cmp edx, 0x60
    jb short .branch_80
    jbe near .branch_15b
    cmp edx, 0x61
    je near .branch_183
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_80:
    cmp edx, 0x40
    je near .branch_216
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_91:
    cmp edx, 0xa
    jb short .branch_c9
    jbe near .branch_1d9
    cmp edx, 0x26
    jb short .branch_b8
    jbe near .branch_130
    cmp edx, 0x27
    je near .branch_2a2
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_b8:
    cmp edx, 0xb
    je near .branch_1e8
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_c9:
    cmp edx, 6
    jb short .branch_e1
    jbe short .branch_fb
    cmp edx, 7
    je near .branch_1ab
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_e1:
    cmp edx, 1
    jne near .branch_2a2
    mov edx, ebx
    mov eax, ecx
    call FUNCTION_31DDC
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_fb:
    cmp dword [ecx*4 + STATE_3164], 0
    jne near .branch_2a2
    cmp dword [ecx*4 + STATE_31A4], 0
    jne near .branch_2a2
    cmp eax, 0x18
    jle short .branch_121
    mov eax, 0x18
.branch_121:
    mov dword [ecx*4 + STATE_30E4], eax
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_130:
    cmp dword [ecx*4 + STATE_3164], 0
    jne near .branch_2a2
    cmp dword [ecx*4 + STATE_31A4], 0
    jne near .branch_2a2
    mov dword [ecx*4 + STATE_3124], ebx
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_15b:
    cmp dword [ebx + STATE_3164], 0
    jne near .branch_2a2
    cmp dword [ebx + STATE_31A4], 0
    jne near .branch_2a2
    add dword [ebx + STATE_3124], eax
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_183:
    cmp dword [ebx + STATE_3164], 0
    jne near .branch_2a2
    cmp dword [ebx + STATE_31A4], 0
    jne near .branch_2a2
    sub dword [ebx + STATE_3124], eax
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_1ab:
    mov edx, dword [ecx*4 + STATE_3224]
    imul edx, ebx
    mov dword [ecx*4 + STATE_31E4], ebx
    mov ebx, 0x7f
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    mov eax, ecx
    call FUNCTION_31BE0
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_1d9:
    mov edx, ecx
    call FUNCTION_3395C
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_1e8:
    mov edx, dword [ecx*4 + STATE_31E4]
    imul edx, ebx
    mov dword [ecx*4 + STATE_3224], ebx
    mov ebx, 0x7f
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    mov eax, ecx
    call FUNCTION_31BE0
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_216:
    cmp eax, edx
    setge al
    xor edx, edx
    mov dl, al
    mov eax, ecx
    call MUSIC_OPERATION_33300
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_22e:
    mov dword [ebx + STATE_31A4], eax
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_23c:
    mov dword [ebx + STATE_3164], eax
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_24a:
    mov eax, ecx
    xor edx, edx
    call MUSIC_OPERATION_33300
    mov eax, ecx
    xor edx, edx
    mov esi, 0x64
    call FUNCTION_31DDC
    mov edx, 0x400
    mov eax, ecx
    mov edi, 0x7f
    call FUNCTION_31C60
    mov edx, esi
    mov eax, ecx
    mov dword [ebx + STATE_31E4], esi
    mov dword [ebx + STATE_3224], edi
    call FUNCTION_31BE0
    mov edx, 0xffffffff
    mov eax, ecx
    call FUNCTION_3395C
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
.branch_29b:
    mov eax, ecx
    call FUNCTION_33A00
.branch_2a2:
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
