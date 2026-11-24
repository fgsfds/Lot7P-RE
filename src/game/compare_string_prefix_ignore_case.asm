bits 32

; Compare up to EBX ASCII bytes without case, stopping at NUL.
compare_string_prefix_ignore_case:
    push ecx
.branch_1:
    test ebx, ebx
    jne short .branch_9
.branch_5:
    xor eax, eax
    jmp short .branch_40
.branch_9:
    mov cl, byte [eax]
    mov ch, byte [edx]
    cmp cl, 0x41
    jb short .branch_1a
    cmp cl, 0x5a
    ja short .branch_1a
    add cl, 0x20
.branch_1a:
    cmp ch, 0x41
    jb short .branch_27
    cmp ch, 0x5a
    ja short .branch_27
    add ch, 0x20
.branch_27:
    cmp cl, ch
    je short .branch_37
    xor eax, eax
    xor edx, edx
    mov al, cl
    mov dl, ch
    sub eax, edx
    jmp short .branch_40
.branch_37:
    test ch, ch
    je short .branch_5
    dec ebx
    inc edx
    inc eax
    jmp short .branch_1
.branch_40:
    pop ecx
    ret
