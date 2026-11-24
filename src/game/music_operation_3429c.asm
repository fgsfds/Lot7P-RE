bits 32

; Music driver operation at original retail campaign entry 0x3429c; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_3429c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    mov esi, eax
    mov edx, dword [STATE_32A8]
    test edx, edx
    je short .branch_23
    lea ebx, [edx + 1]
    xor eax, eax
    mov dword [STATE_32A8], ebx
    jmp near .branch_e2
.branch_23:
    xor edx, edx
    mov word [STATE_F5DA2], dx
    pushfw
    cli
    xor eax, eax
    mov ax, word [esi + 2]
    call FUNCTION_37680
    test eax, eax
    jne short .branch_4e
    popfw
    mov eax, 0xa
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_4e:
    mov byte [STATE_F5DA8], 3
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    xor eax, eax
    mov ax, word [esi + 2]
    xor ecx, ecx
    call WRITE_PORT_BYTE
    xor eax, eax
    xor ebx, ebx
    mov ax, word [esi]
    mov cl, byte [esi + 7]
    push eax
    xor eax, eax
    mov bl, byte [esi + 5]
    mov al, byte [esi + 6]
    xor edx, edx
    push eax
    xor eax, eax
    mov dl, byte [esi + 4]
    mov ax, word [esi + 2]
    call FUNCTION_34050
    mov edx, eax
    test eax, eax
    je short .branch_a1
    popfw
    mov eax, edx
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_a1:
    call FUNCTION_343EC
    mov bx, word [STATE_F5DA2]
    or bl, 1
    mov word [STATE_F5DA2], bx
    inc dword [STATE_32A8]
    popfw
    call FUNCTION_376E0
    test eax, eax
    jne short .branch_e2
    and byte [STATE_F5DA8], 0xfd
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    mov ax, word [esi + 2]
    call WRITE_PORT_BYTE
    xor eax, eax
.branch_e2:
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
