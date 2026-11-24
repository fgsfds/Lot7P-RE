bits 32

; Voice support operation at original retail campaign entry 0x36544; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_36544:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x18
    mov ebx, eax
    mov ecx, eax
    call FUNCTION_36370
    xor cl, 0x20
    mov byte [ebp - 0x24], al
    mov byte [ebp - 0x20], al
    mov eax, ecx
    mov edx, 0x55
    call FUNCTION_36370
    mov byte [ebp - 0x1c], al
    mov byte [ebp - 0x28], al
    mov eax, ebx
    call FUNCTION_363EC
    mov eax, ecx
    xor edx, edx
    call FUNCTION_363EC
    mov eax, ebx
    call FUNCTION_36370
    cmp al, 0x55
    je short .branch_51
    xor al, al
    jmp near .branch_1a0
.branch_51:
    mov eax, ebx
    xor edx, edx
    call FUNCTION_363EC
    mov edx, 0x55
    mov eax, ecx
    call FUNCTION_363EC
    mov eax, ebx
    call FUNCTION_36370
    test al, al
    je short .branch_7d
    xor al, al
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_7d:
    mov edx, 0xaa
    mov eax, ebx
    call FUNCTION_363EC
    mov eax, ecx
    xor edx, edx
    call FUNCTION_363EC
    mov eax, ebx
    call FUNCTION_36370
    cmp al, 0xaa
    je short .branch_a9
    xor al, al
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_a9:
    mov edx, 0xff
    mov eax, ebx
    call FUNCTION_363EC
    mov eax, ecx
    xor edx, edx
    call FUNCTION_363EC
    mov eax, ebx
    call FUNCTION_36370
    cmp al, 0xff
    je short .branch_d5
    xor al, al
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_d5:
    cmp ebx, strict dword 0x3ffff
    ja short .branch_101
    xor edx, edx
    mov eax, ebx
    mov dl, byte [ebp - 0x24]
    call FUNCTION_363EC
    xor edx, edx
    mov eax, ecx
    mov dl, byte [ebp - 0x1c]
    call FUNCTION_363EC
    mov al, 1
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_101:
    mov edx, ebx
    shr edx, 0x12
    xor edi, edi
    mov dword [ebp - 0x2c], edx
    jmp short .branch_180
.branch_10d:
    cmp di, word [ebp - 0x2c]
    je short .branch_186
    xor edx, edx
    mov esi, ebx
    mov dx, di
    and esi, strict dword 0x3ffff
    shl edx, 0x12
    or esi, edx
    mov eax, esi
    mov edx, 0xaa
    call FUNCTION_36370
    mov byte [ebp - 0x18], al
    mov eax, esi
    call FUNCTION_363EC
    mov eax, ecx
    xor edx, edx
    call FUNCTION_363EC
    mov eax, ebx
    call FUNCTION_36370
    cmp al, 0xaa
    jne short .branch_173
    xor edx, edx
    mov eax, ebx
    mov dl, byte [ebp - 0x20]
    call FUNCTION_363EC
    xor edx, edx
    mov eax, ecx
    mov dl, byte [ebp - 0x28]
    call FUNCTION_363EC
    xor al, al
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_173:
    xor edx, edx
    mov eax, esi
    mov dl, byte [ebp - 0x18]
    inc edi
    call FUNCTION_363EC
.branch_180:
    cmp di, 4
    jne short .branch_10d
.branch_186:
    xor edx, edx
    mov eax, ebx
    mov dl, byte [ebp - 0x20]
    call FUNCTION_363EC
    xor edx, edx
    mov eax, ecx
    mov dl, byte [ebp - 0x28]
    call FUNCTION_363EC
    mov al, 2
.branch_1a0:
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
