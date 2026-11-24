bits 32

; Voice runtime operation at the original retail campaign entry 0x30534; retain flags, record fields, and callback ordering.
voice_timer_callback:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    call FUNCTION_3608C
    test eax, eax
    je near .branch_e4
    mov dl, byte [VOICE_RUNTIME_FLAG_0]
    mov ax, word [ACTIVE_VOICE_COUNT]
    test dl, dl
    je short .branch_37
    and eax, strict dword 0xffff
    call VOICE_OPERATION_30448
    mov eax, 1
    jmp near .branch_e6
.branch_37:
    xor ecx, ecx
    mov cx, ax
    imul ecx, ecx, 0xdd
    add ecx, strict dword VOICE_RECORDS
    and byte [ecx], 0xe7
    mov edx, eax
    inc edx
    mov bx, word [VOICE_COUNT]
    cmp dx, bx
    jne short .branch_5c
    xor edx, ebx
.branch_5c:
    xor eax, eax
    mov ax, dx
    imul eax, eax, 0xdd
    mov ecx, VOICE_RECORDS
    mov ebx, edx
    add ecx, eax
    jmp short .branch_99
.branch_72:
    test byte [ecx], 3
    je short .branch_92
    xor eax, eax
    mov ax, bx
    call VOICE_OPERATION_30448
    test eax, eax
    je short .branch_92
    mov eax, 1
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_92:
    inc ebx
    add ecx, strict dword 0xdd
.branch_99:
    cmp bx, word [VOICE_COUNT]
    jb short .branch_72
    mov ecx, VOICE_RECORDS
    xor ebx, ebx
    cmp bx, dx
    jb short .branch_b8
    xor eax, eax
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_b8:
    test byte [ecx], 3
    je short .branch_d8
    xor eax, eax
    mov ax, bx
    call VOICE_OPERATION_30448
    test eax, eax
    je short .branch_d8
    mov eax, 1
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_d8:
    inc ebx
    add ecx, strict dword 0xdd
    cmp bx, dx
    jb short .branch_b8
.branch_e4:
    xor eax, eax
.branch_e6:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
