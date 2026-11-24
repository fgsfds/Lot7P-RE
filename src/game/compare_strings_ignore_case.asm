bits 32

; Compare NUL-terminated ASCII strings without case.
compare_strings_ignore_case:
    push ebx
.branch_1:
    mov bl, byte [eax]
    mov bh, byte [edx]
    cmp bl, 0x41
    jb short .branch_12
    cmp bl, 0x5a
    ja short .branch_12
    add bl, 0x20
.branch_12:
    cmp bh, 0x41
    jb short .branch_1f
    cmp bh, 0x5a
    ja short .branch_1f
    add bh, 0x20
.branch_1f:
    cmp bl, bh
    jne short .branch_2b
    test bh, bh
    je short .branch_2b
    inc edx
    inc eax
    jmp short .branch_1
.branch_2b:
    xor eax, eax
    xor edx, edx
    mov al, bl
    mov dl, bh
    sub eax, edx
    pop ebx
    ret
