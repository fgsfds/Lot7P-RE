bits 32

; Voice runtime operation at the original retail campaign entry 0x30d28; retain flags, record fields, and callback ordering.
voice_operation_30d28:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 0x10
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor esi, esi
    xor ebx, ebx
.branch_16:
    mov eax, 1
    xor edx, edx
    mov cl, bl
    mov dx, word [STATE_F558C]
    shl eax, cl
    test edx, eax
    je short .branch_4c
    mov eax, ebx
    shl eax, 0x12
.branch_31:
    cmp eax, -1
    je short .branch_4c
    lea edx, [ebp - 0x20]
    call VOICE_OPERATION_30A2C
    test byte [ebp - 0x12], 1
    jne short .branch_47
    add esi, dword [ebp - 0x20]
.branch_47:
    mov eax, dword [ebp - 0x1c]
    jmp short .branch_31
.branch_4c:
    inc ebx
    cmp ebx, 4
    jl short .branch_16
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, esi
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
