bits 32

; Runtime library operation at original retail campaign entry 0x373f0; preserve callbacks, ports, register records, and shared returns.
runtime_platform_373f0:
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x10
    push eax
    mov edi, edx
    mov esi, ebx
    mov dword [ebp - 0x10], ecx
    test edx, edx
    je short .branch_16
    mov dword [edx], eax
.branch_16:
    mov edx, dword [ebp - 0x14]
.branch_19:
    mov al, byte [edx]
    inc al
    movzx eax, al
    test byte [eax + STATE_14A0], 2
    je short .branch_2c
    inc edx
    jmp short .branch_19
.branch_2c:
    mov al, byte [edx]
    mov byte [ebp - 8], al
    cmp al, 0x2b
    je short .branch_39
    cmp al, 0x2d
    jne short .branch_3a
.branch_39:
    inc edx
.branch_3a:
    test esi, esi
    jne short .branch_67
    cmp byte [edx], 0x30
    jne short .branch_56
    cmp byte [edx + 1], 0x78
    je short .branch_4f
    cmp byte [edx + 1], 0x58
    jne short .branch_56
.branch_4f:
    mov esi, 0x10
    jmp short .branch_67
.branch_56:
    cmp byte [edx], 0x30
    jne short .branch_62
    mov esi, 8
    jmp short .branch_67
.branch_62:
    mov esi, 0xa
.branch_67:
    cmp esi, 2
    jl short .branch_71
    cmp esi, 0x24
    jle short .branch_83
.branch_71:
    call FUNCTION_26546
    mov dword [eax], 0xd
    xor eax, eax
    jmp near .branch_128
.branch_83:
    cmp esi, 0x10
    jne short .branch_9c
    cmp byte [edx], 0x30
    jne short .branch_9c
    cmp byte [edx + 1], 0x78
    je short .branch_99
    cmp byte [edx + 1], 0x58
    jne short .branch_9c
.branch_99:
    add edx, 2
.branch_9c:
    mov byte [ebp - 4], 0
    mov dword [ebp - 0xc], edx
    xor ebx, ebx
.branch_a5:
    xor eax, eax
    mov al, byte [edx]
    call FUNCTION_37530
    cmp eax, esi
    jge short .branch_c4
    mov ecx, ebx
    imul ebx, esi
    add ebx, eax
    cmp ebx, ecx
    jae short .branch_c1
    mov byte [ebp - 4], 1
.branch_c1:
    inc edx
    jmp short .branch_a5
.branch_c4:
    cmp edx, dword [ebp - 0xc]
    jne short .branch_cc
    mov edx, dword [ebp - 0x14]
.branch_cc:
    test edi, edi
    je short .branch_d2
    mov dword [edi], edx
.branch_d2:
    cmp dword [ebp - 0x10], 1
    jne short .branch_ec
    cmp ebx, strict dword 0x80000000
    jb short .branch_ec
    jne short .branch_e8
    cmp byte [ebp - 8], 0x2d
    je short .branch_ec
.branch_e8:
    mov byte [ebp - 4], 1
.branch_ec:
    cmp byte [ebp - 4], 0
    je short .branch_11e
    call FUNCTION_26546
    mov dword [eax], 0xe
    cmp dword [ebp - 0x10], 0
    jne short .branch_10a
    mov eax, 0xffffffff
    jmp short .branch_128
.branch_10a:
    cmp byte [ebp - 8], 0x2d
    jne short .branch_117
    mov eax, 0x80000000
    jmp short .branch_128
.branch_117:
    mov eax, 0x7fffffff
    jmp short .branch_128
.branch_11e:
    cmp byte [ebp - 8], 0x2d
    jne short .branch_126
    neg ebx
.branch_126:
    mov eax, ebx
.branch_128:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    ret
