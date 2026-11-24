bits 32

; Voice runtime operation at the original retail campaign entry 0x300c4; retain flags, record fields, and callback ordering.
voice_operation_300c4:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    mov esi, edx
    mov ecx, ebx
    and eax, strict dword 0xffff
    imul eax, eax, 0xdd
    add eax, strict dword VOICE_RECORDS
    mov bl, byte [eax + 2]
    and bl, 1
    cmp bl, 1
    sete bl
    mov edx, dword [eax + 0x14]
    mov bh, bl
    mov edx, dword [edx]
    mov eax, dword [eax + 4]
    test ecx, ecx
    je short .branch_39
    inc eax
    test bl, bl
    jne short .branch_39
    inc eax
.branch_39:
    test bh, bh
    je short .branch_52
    mov ebx, esi
    jmp short .branch_4b
.branch_41:
    inc edx
    mov cl, byte [eax]
    add eax, 2
    dec ebx
    mov byte [edx - 1], cl
.branch_4b:
    test bx, bx
    ja short .branch_41
    jmp short .branch_73
.branch_52:
    xor ecx, ecx
    mov cx, si
    sar ecx, 1
    mov ebx, ecx
    jmp short .branch_6e
.branch_5d:
    inc edx
    mov cl, byte [eax]
    inc eax
    dec ebx
    mov byte [edx - 1], cl
    inc edx
    mov cl, byte [eax]
    add eax, 3
    mov byte [edx - 1], cl
.branch_6e:
    test bx, bx
    ja short .branch_5d
.branch_73:
    lea esp, [ebp - 8]
    pop esi
    pop ecx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
