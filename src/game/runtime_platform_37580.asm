bits 32

; Interrupt entry with full register/segment save and IRETD; retain its trailing alignment instruction.
runtime_platform_37580:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call FUNCTION_25848
    xor ah, ah
    mov al, byte [STATE_F5DAC]
    and eax, strict dword 0xffff
    call FUNCTION_36F28
    cmp word [STATE_F5DA4], 0
    je short .branch_3d
    mov bx, word [STATE_F5DA2]
    or bl, 2
    mov word [STATE_F5DA2], bx
    jmp short .branch_71
.branch_3d:
    mov ax, word [STATE_F5DA4]
    inc word [STATE_F5DA4]
    push ds
    pop es
.branch_4c:
    and word [STATE_F5DA2], 0xfffd
    call FUNCTION_357E0
    test word [STATE_F5DA2], 2
    jne short .branch_4c
    mov ax, word [STATE_F5DA4]
    dec word [STATE_F5DA4]
.branch_71:
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
    lea eax, [byte eax + 0]
