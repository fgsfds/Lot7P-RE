bits 32

; Compare NUL-terminated strings through word-sized scans and retain shared exits.
compare_strings_words:
    push ebx
    push ecx
    db 0x8b, 0xd8 ; mov ebx, eax (original register encoding)
    db 0x3b, 0xc2 ; cmp eax, edx (original register encoding)
    je short .branch_74
.branch_8:
    mov eax, dword [ebx]
    mov ecx, dword [edx]
    db 0x3b, 0xc8 ; cmp ecx, eax (original register encoding)
    jne short .branch_79
    not ecx
    add eax, strict dword 0xfefefeff
    db 0x23, 0xc1 ; and eax, ecx (original register encoding)
    and eax, strict dword 0x80808080
    jne short .branch_74
    mov eax, dword [ebx + 4]
    mov ecx, dword [edx + 4]
    db 0x3b, 0xc8 ; cmp ecx, eax (original register encoding)
    jne short .branch_79
    not ecx
    add eax, strict dword 0xfefefeff
    db 0x23, 0xc1 ; and eax, ecx (original register encoding)
    and eax, strict dword 0x80808080
    jne short .branch_74
    mov eax, dword [ebx + 8]
    mov ecx, dword [edx + 8]
    db 0x3b, 0xc8 ; cmp ecx, eax (original register encoding)
    jne short .branch_79
    not ecx
    add eax, strict dword 0xfefefeff
    db 0x23, 0xc1 ; and eax, ecx (original register encoding)
    and eax, strict dword 0x80808080
    jne short .branch_74
    mov eax, dword [ebx + 0xc]
    mov ecx, dword [edx + 0xc]
    db 0x3b, 0xc8 ; cmp ecx, eax (original register encoding)
    jne short .branch_79
    add ebx, 0x10
    add edx, 0x10
    not ecx
    add eax, strict dword 0xfefefeff
    db 0x23, 0xc1 ; and eax, ecx (original register encoding)
    and eax, strict dword 0x80808080
    je short .branch_8
.branch_74:
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    pop ecx
    pop ebx
    ret
.branch_79:
    db 0x3a, 0xc1 ; cmp al, cl (original register encoding)
    jne short .branch_9a
    cmp al, 0
    je short .branch_74
    db 0x3a, 0xe5 ; cmp ah, ch (original register encoding)
    jne short .branch_9a
    cmp ah, 0
    je short .branch_74
    shr eax, 0x10
    shr ecx, 0x10
    db 0x3a, 0xc1 ; cmp al, cl (original register encoding)
    jne short .branch_9a
    cmp al, 0
    je short .branch_74
    db 0x3a, 0xe5 ; cmp ah, ch (original register encoding)
.branch_9a:
    db 0x1b, 0xc0 ; sbb eax, eax (original register encoding)
    or al, 1
    pop ecx
    pop ebx
    ret
