bits 32

; Shared runtime/library entry at retail campaign 0x2ddae; retain register, stack, callback, and shared-exit contracts.
shared_library_2ddae:
.branch_0:
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    sub esp, 0x4c
    mov esi, ebx
    mov dword [ebp - 0x24], eax
    xor eax, eax
    mov edi, edx
    mov byte [ebp - 0x10], al
    mov dword [ebp - 0x14], eax
    jmp short .branch_69
.branch_1a:
    lea ebx, [ebp - 0x24]
    mov edx, esi
    call FUNCTION_2DF93
    mov edi, eax
    mov al, byte [eax]
    inc edi
    mov byte [ebp - 0xf], al
    test al, al
    je near .branch_1db
    cmp al, 0x6e
    jne near .branch_c6
    test byte [ebp - 0x10], 0x20
    je short .branch_87
    test byte [ebp - 0x10], 0x80
    je short .branch_58
.branch_48:
    add dword [esi], 8
    mov eax, dword [esi]
    les edx, [eax - 8]
    mov eax, dword [ebp - 0x14]
    mov dword es:[edx], eax
    jmp short .branch_69
.branch_58:
    test byte [ebp - 0x10], 0x40
.branch_5c:
    add dword [esi], 4
    mov eax, dword [esi]
    mov edx, dword [eax - 4]
    mov eax, dword [ebp - 0x14]
    mov dword [edx], eax
.branch_69:
    cmp byte [edi], 0
    je near .branch_1db
    lea eax, [edi + 1]
    cmp byte [edi], 0x25
    je short .branch_1a
    xor edx, edx
    mov dl, byte [edi]
    mov edi, eax
    lea eax, [ebp - 0x24]
    call ecx
    jmp short .branch_69
.branch_87:
    test byte [ebp - 0x10], 0x10
    je short .branch_ba
    test byte [ebp - 0x10], 0x80
    je short .branch_a5
    add dword [esi], 8
    mov eax, dword [esi]
    les edx, [eax - 8]
    mov ax, word [ebp - 0x14]
    db 0x66, 0x26, 0x89, 0x2 ; mov word es:[edx], ax (original prefix order)
    jmp short .branch_69
.branch_a5:
    test byte [ebp - 0x10], 0x40
    add dword [esi], 4
    mov eax, dword [esi]
    mov edx, dword [eax - 4]
    mov ax, word [ebp - 0x14]
    mov word [edx], ax
    jmp short .branch_69
.branch_ba:
    test byte [ebp - 0x10], 0x80
    jne short .branch_48
    test byte [ebp - 0x10], 0x40
    jmp short .branch_5c
.branch_c6:
    lea eax, [ebp - 0x4c]
    lea ebx, [ebp - 0x24]
    mov edx, esi
    call FUNCTION_2E250
    mov es, edx
    mov ebx, eax
    test byte [ebp - 0x10], 8
    jne short .branch_f8
    cmp byte [ebp - 0xe], 0x20
    jne short .branch_f8
.branch_e3:
    dec dword [ebp - 0x20]
    cmp dword [ebp - 0x20], 0
    jl short .branch_f8
    xor edx, edx
    lea eax, [ebp - 0x24]
    mov dl, byte [ebp - 0xe]
    call ecx
    jmp short .branch_e3
.branch_f8:
    lea eax, [ebp - 0xd]
    mov dword [ebp - 4], eax
.branch_fe:
    mov eax, dword [ebp - 4]
    cmp byte [eax], 0
    je short .branch_11d
    mov edx, dword [ebp - 4]
    xor eax, eax
    mov al, byte [edx]
    mov dword [ebp - 8], eax
    lea eax, [ebp - 0x24]
    mov edx, dword [ebp - 8]
    inc dword [ebp - 4]
    call ecx
    jmp short .branch_fe
.branch_11d:
    mov eax, dword [ebp - 0x18]
    dec dword [ebp - 0x18]
    test eax, eax
    je short .branch_133
    lea eax, [ebp - 0x24]
    mov edx, 0x30
    call ecx
    jmp short .branch_11d
.branch_133:
    test byte [ebp - 0x10], 8
    jne short .branch_154
    cmp byte [ebp - 0xe], 0x20
    je short .branch_154
.branch_13f:
    dec dword [ebp - 0x20]
    cmp dword [ebp - 0x20], 0
    jl short .branch_154
    xor edx, edx
    lea eax, [ebp - 0x24]
    mov dl, byte [ebp - 0xe]
    call ecx
    jmp short .branch_13f
.branch_154:
    cmp byte [ebp - 0xf], 0x73
    je short .branch_160
    cmp byte [ebp - 0xf], 0x53
    jne short .branch_196
.branch_160:
    test byte [ebp - 0x10], 0x20
    je short .branch_17f
.branch_166:
    mov eax, dword [ebp - 0x1c]
    dec dword [ebp - 0x1c]
    test eax, eax
    je short .branch_1ad
    xor edx, edx
    lea eax, [ebp - 0x24]
    mov dl, byte es:[ebx]
    call ecx
    add ebx, 2
    jmp short .branch_166
.branch_17f:
    mov eax, dword [ebp - 0x1c]
    dec dword [ebp - 0x1c]
    test eax, eax
    je short .branch_1ad
    xor edx, edx
    lea eax, [ebp - 0x24]
    mov dl, byte es:[ebx]
    call ecx
    inc ebx
    jmp short .branch_17f
.branch_196:
    mov eax, dword [ebp - 0x1c]
    dec dword [ebp - 0x1c]
    test eax, eax
    je short .branch_1ad
    xor edx, edx
    lea eax, [ebp - 0x24]
    mov dl, byte es:[ebx]
    call ecx
    inc ebx
    jmp short .branch_196
.branch_1ad:
    test byte [ebp - 0x10], 8
    je near .branch_69
    cmp dword [ebp - 0x20], 0
    jle near .branch_69
.branch_1c1:
    mov eax, dword [ebp - 0x20]
    dec dword [ebp - 0x20]
    test eax, eax
    je near .branch_69
    lea eax, [ebp - 0x24]
    mov edx, 0x20
    call ecx
    jmp short .branch_1c1
.branch_1db:
    mov eax, dword [ebp - 0x14]
    mov esp, ebp
    pop ebp
    pop es
    pop edi
    pop esi
    ret
