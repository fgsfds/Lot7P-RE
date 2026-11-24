bits 32

; Runtime floating helper at retail campaign 3AE5Ch; retain original widths and shared exits.
runtime_float_3ae5c:
.branch_0:
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0xc
    mov edi, edx
    mov dword [ebp - 0xc], ecx
    mov esi, eax
    mov eax, ebx
    test edx, edx
    jge short .branch_1d
    mov byte [ebp - 4], 0x2d
    neg edi
    jmp short .branch_21
.branch_1d:
    mov byte [ebp - 4], 0x2b
.branch_21:
    mov ebx, 0x64
    mov ecx, 3
    cmp edi, ebx
    jge short .branch_44
    mov ebx, 0xa
    mov ecx, 2
    cmp edi, ebx
    jge short .branch_44
    mov ecx, 1
    mov ebx, ecx
.branch_44:
    test eax, eax
    jne short .branch_54
    mov eax, 2
    cmp ecx, 3
    jne short .branch_54
    mov eax, ecx
.branch_54:
    lea edx, [eax + 1]
    mov dword [ebp - 8], edx
    cmp edx, dword [ebp - 0xc]
    jg short .branch_9b
    cmp ecx, eax
    jg short .branch_97
    mov dl, byte [ebp - 4]
    mov byte [esi], dl
.branch_68:
    inc esi
    cmp eax, ecx
    jle short .branch_73
    dec eax
    mov byte [esi], 0x30
    jmp short .branch_68
.branch_73:
    mov eax, edi
    cdq
    idiv ebx
    add eax, 0x30
    mov byte [esi], al
    mov eax, edi
    cdq
    idiv ebx
    mov ecx, 0xa
    mov eax, ebx
    mov edi, edx
    cdq
    idiv ecx
    inc esi
    mov ebx, eax
    test eax, eax
    je short .branch_9b
    jmp short .branch_73
.branch_97:
    inc ecx
    mov dword [ebp - 8], ecx
.branch_9b:
    mov eax, dword [ebp - 8]
    leave
    pop edi
    pop esi
    ret
