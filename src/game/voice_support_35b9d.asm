bits 32

; Rebase the voice port register array after validating its port range.
voice_support_35b9d:
    push ebx
    push ecx
    push esi
    cmp eax, strict dword 0x210
    jb short .branch_41
    nop
    nop
    nop
    nop
    cmp eax, strict dword 0x260
    ja short .branch_41
    nop
    nop
    nop
    nop
    movzx ebx, word [VOICE_DELAY_PORT]
    db 0x2b, 0xc3 ; sub eax, ebx (original register encoding)
    je short .branch_3a
    nop
    nop
    nop
    nop
    mov esi, VOICE_DELAY_PORT
    mov ecx, 0xd
.branch_32:
    add word [esi], ax
    add esi, 2
    loop .branch_32
.branch_3a:
    db 0x33, 0xc0 ; xor eax, eax (original register encoding)
    jmp short .branch_46
    nop
    nop
    nop
.branch_41:
    mov eax, 1
.branch_46:
    pop esi
    pop ecx
    pop ebx
    ret
