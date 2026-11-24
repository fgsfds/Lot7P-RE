bits 32

; Install the emulation exception handler for the active extender.
install_emulation_exception:
    push ebx
    push ecx
    push esi
    push edi
    push es
    push ebp
    mov ebp, esp
    push edx
    mov edx, eax
    mov ax, 0x1600
    int 0x2f
    test al, al
    je short .branch_79
    cmp al, 0x80
    je short .branch_79
    xor al, al
    xor dx, dx
    xor cx, cx
    xor bx, bx
    mov ah, 0xfa
    int 0x2f
    cmp ax, strict word 0x666
    jne near .branch_c8
    mov al, 0x22
    xor dx, dx
    xor cx, cx
    xor bx, bx
    mov ah, 0xfa
    int 0x2f
    test ax, ax
    jne near .branch_c8
    mov al, 0x1e
    xor dx, dx
    xor cx, cx
    xor bx, bx
    mov byte [STATE_36F5], 1
    mov ah, 0xfa
    int 0x2f
    mov eax, cs
    mov ebx, STATE_F5FBC
    mov dx, ax
    mov ecx, ebx
    mov al, 0x20
    shr ecx, 0x10
    mov ah, 0xfa
    int 0x2f
    mov al, 1
    jmp short .branch_ca
.branch_79:
    test edx, edx
    jne short .branch_84
    cmp word [ebp - 4], 0
    je short .branch_c8
.branch_84:
    mov esi, STATE_1398
    mov ax, 0xa00
    push es
    int 0x31
    sbb eax, eax
    pop es
    test eax, eax
    jne short .branch_c8
    mov eax, 7
    mov ebx, FPU_EMULATION_HANDLER
    mov ecx, cs
    call FUNCTION_2586B
    mov es, word [ebp - 4]
    mov byte es:[edx + 0x3e], 1
    or byte es:[edx + 0x40], 4
    mov eax, cr0
    or al, 4
    mov cr0, eax
    mov ah, 0x30
    int 0x21
    mov byte [STATE_36F4], 1
.branch_c8:
    xor al, al
.branch_ca:
    leave
    pop es
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
