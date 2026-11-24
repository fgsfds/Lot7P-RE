bits 32

; Voice support operation at original retail campaign entry 0x35ee4; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35ee4:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    mov edx, eax
    cmp dword [STATE_336C], 0
    jne short .branch_19
    xor eax, eax
    jmp near .branch_123
.branch_19:
    mov eax, dword [STATE_F5DD4]
    add dword [STATE_F5DD8], eax
    mov esi, dword [STATE_F5DD0]
    test esi, esi
    jne short .branch_3f
    mov dword [STATE_336C], esi
    xor eax, eax
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_3f:
    xor esi, esi
    mov si, word [STATE_F5DCC]
    mov eax, 0x10000
    sub eax, esi
    mov esi, eax
    cmp esi, dword [STATE_F5DD0]
    jbe short .branch_5f
    mov esi, dword [STATE_F5DD0]
.branch_5f:
    mov dword [STATE_F5DD4], esi
    pushfw
    cli
    test dl, 1
    je short .branch_af
    xor eax, eax
    mov ax, word [STATE_F5DCC]
    xor ecx, ecx
    mov cx, word [STATE_F5DCE]
    push eax
    test byte [STATE_F5DDC], 2
    je short .branch_8f
    mov eax, 0x44
    jmp short .branch_94
.branch_8f:
    mov eax, 0x48
.branch_94:
    xor ebx, ebx
    mov bx, ax
    mov edx, dword [STATE_F5DD4]
    xor eax, eax
    call FUNCTION_36BAC
    xor eax, eax
    mov edx, 0x41
    jmp short .branch_dd
.branch_af:
    xor eax, eax
    mov ax, word [STATE_F5DCC]
    xor ecx, ecx
    mov cx, word [STATE_F5DCE]
    push eax
    mov edx, dword [STATE_F5DD4]
    mov ebx, 0x44
    mov eax, 1
    call FUNCTION_36BAC
    xor eax, eax
    mov edx, 0x49
.branch_dd:
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DDC]
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    call FUNCTION_35B89
    popfw
    sub dword [STATE_F5DD0], esi
    add word [STATE_F5DCC], si
    mov ax, word [STATE_F5DCE]
    inc word [STATE_F5DCE]
    mov eax, 1
.branch_123:
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
