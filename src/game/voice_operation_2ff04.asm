bits 32

; Voice runtime operation at the original retail campaign entry 0x2ff04; retain flags, record fields, and callback ordering.
voice_operation_2ff04:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 8
    mov edi, eax
    imul esi, eax, 0xdd
    xor ecx, ecx
    add esi, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ax, word [esi + 0x2e]
    mov cx, ax
    mov dword [ebp - 0x18], eax
    lea eax, [ecx*4]
    xor bl, bl
    add eax, ecx
    mov byte [esi + 0x40], bl
    test byte [nosplit esi + eax*2 + 0x4b], 1
    je near .branch_120
.branch_46:
    mov edx, dword [ebp - 0x18]
    inc edx
    cmp dx, 0xf
    jne short .branch_52
    xor edx, edx
.branch_52:
    xor eax, eax
    mov ax, word [ebp - 0x18]
    mov dword [ebp - 0x1c], eax
    mov ecx, dword [ebp - 0x1c]
    shl eax, 2
    add eax, ecx
    add eax, eax
    lea ecx, [esi + eax]
    test byte [ecx + 0x4b], 4
    je short .branch_9e
    cmp dx, word [esi + 0x30]
    je short .branch_a9
    and edx, strict dword 0xffff
    lea eax, [edx*4]
    add eax, edx
    test byte [nosplit esi + eax*2 + 0x4b], 1
    je short .branch_a9
    mov eax, dword [ecx + 0x43]
    mov ebx, dword [ecx + 0x47]
    mov ecx, dword [esi + 0x1c]
    add eax, ebx
    cmp eax, ecx
    sete bl
    inc bl
    jmp short .branch_a9
.branch_9e:
    cmp dx, word [esi + 0x30]
    je short .branch_a9
    mov dword [ebp - 0x18], edx
    jmp short .branch_46
.branch_a9:
    xor ecx, ecx
    mov cx, word [ebp - 0x18]
    lea eax, [ecx*4]
    add eax, ecx
    add eax, eax
    lea ecx, [esi + eax]
    mov eax, dword [ecx + 0x43]
    add eax, dword [ecx + 0x47]
    test byte [esi + 2], 1
    jne short .branch_ce
    call VOICE_HELPER_35A80
.branch_ce:
    dec eax
    cmp bl, 1
    jb short .branch_dd
    jbe short .branch_e7
    cmp bl, 2
    je short .branch_f1
    jmp short .branch_f9
.branch_dd:
    test bl, bl
    jne short .branch_f9
    and byte [esi + 0x3e], 0xf7
    jmp short .branch_f5
.branch_e7:
    and byte [esi + 0x3e], 0xf7
    or byte [esi + 0x3f], 4
    jmp short .branch_f9
.branch_f1:
    or byte [esi + 0x3e], 8
.branch_f5:
    and byte [esi + 0x3f], 0xfb
.branch_f9:
    mov ecx, 4
    mov ebx, 5
    mov edx, eax
    mov eax, edi
    call WRITE_VOICE_ADDRESSES
    mov ax, word [esi]
    xor ah, ah
    and al, 3
    cmp ax, strict word 3
    je short .branch_120
    mov eax, edi
    call VOICE_OPERATION_2F900
.branch_120:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
