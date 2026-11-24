bits 32

; Restore the previous emulation exception handler.
restore_emulation_exception:
    push ebx
    push ecx
    push es
    mov es, edx
    cmp byte [STATE_36F5], 0
    je short .branch_32
    mov eax, cs
    mov dx, ax
    xor cx, cx
    xor bx, bx
    mov al, 0x21
    mov ah, 0xfa
    int 0x2f
    mov al, 0x1f
    xor dx, dx
    xor cx, cx
    xor bx, bx
    mov ah, 0xfa
    int 0x2f
    mov al, 1
    jmp short .branch_53
.branch_32:
    cmp byte [STATE_36F4], 0
    je short .branch_51
    mov byte es:[eax + 0x3e], 0
    and byte es:[eax + 0x40], 0xfb
    mov eax, cr0
    and al, 0xfb
    mov cr0, eax
    mov ah, 0x30
    int 0x21
.branch_51:
    xor al, al
.branch_53:
    pop es
    pop ecx
    pop ebx
    ret
