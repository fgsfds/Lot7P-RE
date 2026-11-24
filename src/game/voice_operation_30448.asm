bits 32

; Voice runtime operation at the original retail campaign entry 0x30448; retain flags, record fields, and callback ordering.
voice_operation_30448:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edi, eax
    imul esi, eax, 0xdd
    add esi, strict dword VOICE_RECORDS
    mov eax, dword [esi + 0x28]
    cmp eax, dword [esi + 0x24]
    jae near .branch_dd
    xor edx, edx
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    test byte [nosplit esi + eax*2 + 0x4b], 1
    jne near .branch_dd
    cmp dword [esi + 0xc], 0
    je short .branch_53
    mov eax, edi
    call VOICE_OPERATION_30150
    mov eax, 1
    jmp near .branch_df
.branch_53:
    cmp dword [esi + 0xd9], 0
    je near .branch_dd
    push ds
    mov eax, 1
    lea ecx, [esi + 0xc]
    mov edx, edi
    lea ebx, [esi + 4]
    call dword [esi + 0xd9]
    mov edx, eax
    pop ds
    mov bx, word [esi]
    test bx, bx
    je short .branch_dd
    cmp edx, 1
    jb short .branch_8d
    jbe short .branch_a6
    cmp edx, 3
    je short .branch_c2
    jmp short .branch_dd
.branch_8d:
    test edx, edx
    jne short .branch_dd
    mov eax, ebx
    xor ah, bh
    and al, 3
    cmp ax, strict word 2
    jne short .branch_dd
    mov eax, edi
    call VOICE_OPERATION_2FD88
    jmp short .branch_dd
.branch_a6:
    cmp dword [esi + 0xc], 0
    je short .branch_b3
    mov eax, edi
    call VOICE_OPERATION_30150
.branch_b3:
    mov eax, 1
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_c2:
    mov dh, byte [esi]
    and dh, 0xfc
    mov bl, dh
    or bl, 2
    mov eax, 1
    mov byte [esi], bl
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
.branch_dd:
    xor eax, eax
.branch_df:
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
