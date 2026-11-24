bits 32

; Runtime library operation at original retail campaign entry 0x3774b; preserve callbacks, ports, register records, and shared returns.
runtime_platform_3774b:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push es
    push fs
    cmp dword [STATE_32C4], 0
    jne near .branch_d7
    mov fs, word [STATE_2768]
    xor ebx, ebx
    mov eax, fs
    mov edi, dword [STATE_2764]
    mov es, eax
    mov eax, edi
.branch_29:
    cmp byte es:[eax], 0
    je short .branch_41
.branch_2f:
    lea edx, [eax + 1]
    cmp byte es:[eax], 0
    je short .branch_3c
    mov eax, edx
    jmp short .branch_2f
.branch_3c:
    mov eax, edx
    inc ebx
    jmp short .branch_29
.branch_41:
    sub eax, edi
    call FUNCTION_23658
    mov ecx, eax
    mov edx, eax
    test eax, eax
    je near .branch_d7
    mov eax, ebx
    shl eax, 2
    add eax, 4
    add eax, ebx
    call FUNCTION_23658
    test eax, eax
    je short .branch_d0
    mov dword [STATE_32C4], eax
    xor esi, esi
    mov eax, fs
    xor ecx, ecx
    mov es, eax
    mov eax, edi
.branch_76:
    mov ebx, dword [STATE_32C4]
    mov dword [ecx + ebx], edx
.branch_7f:
    mov bl, byte es:[eax]
    inc eax
    mov byte [edx], bl
    inc edx
    test bl, bl
    jne short .branch_7f
    add ecx, 4
    inc esi
    cmp byte es:[eax], 0
    jne short .branch_76
    mov eax, esi
    mov edx, dword [STATE_32C4]
    shl eax, 2
    mov dword [eax + edx], 0
    mov edx, dword [STATE_32C4]
    add eax, 4
    add edx, eax
    mov ecx, esi
    mov edi, edx
    xor al, al
    mov dword [STATE_32C8], edx
    push es
    push ds
    pop es
    push edi
    mov ah, al
    shr ecx, 1
    db 0xf2, 0x66, 0xab ; repne stosw  (original prefix order)
    adc ecx, ecx
    repne stosb
    pop edi
    pop es
    jmp short .branch_d7
.branch_d0:
    mov eax, ecx
    call FUNCTION_23A08
.branch_d7:
    pop fs
    pop es
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
