bits 32

; Audio/library operation at retail campaign 0x2b550; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_library_2b550:
.branch_0:
    push ebx
    push ecx
    cmp edx, 4
    jbe short .branch_c
    mov edx, 4
.branch_c:
    mov ebx, eax
    xor eax, eax
.branch_10:
    mov ecx, edx
    dec edx
    test ecx, ecx
    je short .branch_23
    xor ecx, ecx
    shl eax, 8
    mov cl, byte [ebx]
    inc ebx
    add eax, ecx
    jmp short .branch_10
.branch_23:
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_28:
    push ebx
    push ecx
    push edx
    sub esp, 4
    mov ebx, eax
    mov eax, dword [eax + 0x18]
    inc eax
    xor edx, edx
    mov dl, byte [eax - 1]
    mov dword [ebx + 0x18], eax
    test dl, 0x80
    je short .branch_66
    and edx, 0x7f
.branch_44:
    mov eax, dword [ebx + 0x18]
    mov cl, byte [eax]
    mov byte [esp], cl
    and cl, 0x7f
    and ecx, strict dword 0xff
    inc eax
    shl edx, 7
    mov dword [ebx + 0x18], eax
    mov ah, byte [esp]
    add edx, ecx
    test ah, 0x80
    jne short .branch_44
.branch_66:
    mov eax, edx
    add esp, 4
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push edx
    xor edx, edx
    mov dword [STATE_EF218], edx
    mov edx, dword [STATE_EF1D0]
    test edx, edx
    je short .branch_b5
.branch_84:
    mov ebx, dword [STATE_EF218]
    mov eax, dword [edx + 0x14]
    inc ebx
    mov dword [edx + 0x18], eax
    mov eax, edx
    mov dword [STATE_EF218], ebx
    call .branch_28
    mov dword [edx + 0xc], 1
    mov dword [edx + 0x10], 0
    mov dword [edx + 8], eax
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_84
.branch_b5:
    pop edx
    pop ebx
    ret
