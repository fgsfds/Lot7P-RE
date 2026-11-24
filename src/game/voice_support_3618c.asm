bits 32

; Voice support operation at original retail campaign entry 0x3618c; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_3618c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0xc
    mov esi, eax
    mov edi, edx
    pushfw
    cli
    call FUNCTION_35BFB
    mov edx, 0xffffffff
    mov ebx, 1
    xor eax, eax
    mov dword [ebp - 0x18], edx
    mov dword [ebp - 0x14], ebx
    jmp near .branch_e8
.branch_2d:
    mov ebx, 1
    mov ecx, eax
    shl ebx, cl
    mov ecx, ebx
    mov ebx, dword [STATE_F5F6C]
    test ecx, ebx
    jne short .branch_88
    mov edx, ebx
    xor ebx, ebx
    or edx, ecx
    mov bx, ax
    mov dword [STATE_F5F6C], edx
    lea edx, [ebx*4]
    sub edx, ebx
    mov eax, dword [STATE_3370]
    mov dword [edx*4 + STATE_F5DF0], esi
    mov dword [edx*4 + STATE_F5DEC], eax
    inc eax
    mov dword [edx*4 + STATE_F5DF4], edi
    mov dword [STATE_3370], eax
    call FUNCTION_35C22
    popfw
    mov eax, ebx
    jmp near .branch_164
.branch_88:
    xor ebx, ebx
    mov bx, ax
    mov dword [ebp - 0x1c], ebx
    mov ecx, dword [ebp - 0x1c]
    shl ebx, 2
    sub ebx, ecx
    shl ebx, 2
    mov ecx, dword [ebx + STATE_F5DF0]
    cmp ecx, dword [ebp - 0x14]
    jb short .branch_e7
    ja short .branch_b3
    mov ecx, dword [ebp - 0x18]
    cmp ecx, dword [ebx + STATE_F5DEC]
    jbe short .branch_cd
.branch_b3:
    xor ecx, ecx
    mov cx, ax
    lea edx, [ecx*4]
    sub edx, ecx
    mov edx, dword [edx*4 + STATE_F5DEC]
    mov dword [ebp - 0x18], edx
    mov edx, ecx
.branch_cd:
    xor ebx, ebx
    mov bx, ax
    mov dword [ebp - 0x1c], ebx
    mov ecx, dword [ebp - 0x1c]
    shl ebx, 2
    sub ebx, ecx
    mov ebx, dword [ebx*4 + STATE_F5DF0]
    mov dword [ebp - 0x14], ebx
.branch_e7:
    inc eax
.branch_e8:
    cmp ax, word [STATE_F5DA0]
    jb near .branch_2d
    cmp edx, -1
    je short .branch_15b
    lea eax, [edx*4]
    sub eax, edx
    shl eax, 2
    cmp dword [eax + STATE_F5DF4], 0
    je short .branch_119
    mov ebx, eax
    mov eax, edx
    call dword [ebx + STATE_F5DF4]
.branch_119:
    mov eax, 1
    mov cl, dl
    shl eax, cl
    mov ecx, dword [STATE_F5F6C]
    or ecx, eax
    lea eax, [edx*4]
    sub eax, edx
    mov ebx, dword [STATE_3370]
    mov dword [eax*4 + STATE_F5DF0], esi
    mov dword [STATE_F5F6C], ecx
    mov dword [eax*4 + STATE_F5DEC], ebx
    inc ebx
    mov dword [eax*4 + STATE_F5DF4], edi
    mov dword [STATE_3370], ebx
.branch_15b:
    call FUNCTION_35C22
    popfw
    mov eax, edx
.branch_164:
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
