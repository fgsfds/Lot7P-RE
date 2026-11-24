bits 32

; Voice runtime operation at the original retail campaign entry 0x30a64; retain flags, record fields, and callback ordering.
voice_operation_30a64:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10
    mov byte [STATE_3374], 1
    xor edx, edx
    xor ebx, ebx
    mov word [STATE_F558C], dx
.branch_1d:
    mov esi, ebx
    shl esi, 0x12
    mov eax, esi
    call VOICE_HELPER_36544
    test al, al
    je short .branch_70
    mov eax, 1
    mov edx, 0x40000
    mov cl, bl
    mov dword [ebp - 0x24], edx
    shl eax, cl
    xor dl, dl
    mov cx, word [STATE_F558C]
    mov byte [ebp - 0x16], dl
    or ecx, eax
    lea edx, [ebp - 0x24]
    mov word [STATE_F558C], cx
    mov ecx, 0xffffffff
    mov eax, esi
    mov edi, ecx
    mov dword [ebp - 0x20], ecx
    xor edi, ecx
    mov dword [ebp - 0x1c], ecx
    mov word [ebp - 0x18], di
    call VOICE_OPERATION_309F0
.branch_70:
    inc ebx
    cmp ebx, 4
    jl short .branch_1d
    cmp word [STATE_F558C], 0
    jne short .branch_87
    mov eax, 6
    jmp short .branch_a1
.branch_87:
    mov eax, 0x1e
    xor edx, edx
    call VOICE_HELPER_363EC
    mov eax, 0x1f
    xor edx, edx
    call VOICE_HELPER_363EC
    xor eax, eax
.branch_a1:
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
