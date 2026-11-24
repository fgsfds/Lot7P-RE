bits 32

; Second interrupt entry with full register/segment save and IRETD.
runtime_platform_375fc:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call FUNCTION_25848
    xor ah, ah
    mov al, byte [STATE_F5DAB]
    and eax, strict dword 0xffff
    call FUNCTION_36F28
    cmp dword [STATE_36E8], 0
    je short .branch_3c
    mov dx, word [STATE_F5DA2]
    or dl, 8
    mov word [STATE_F5DA2], dx
    jmp short .branch_76
.branch_3c:
    mov eax, dword [STATE_36E8]
    inc dword [STATE_36E8]
    push ds
    pop es
.branch_49:
    mov bx, word [STATE_F5DA2]
    and bl, 0xf7
    mov word [STATE_F5DA2], bx
    call FUNCTION_35728
    mov cx, word [STATE_F5DA2]
    test cl, 8
    jne short .branch_49
    mov eax, dword [STATE_36E8]
    dec dword [STATE_36E8]
.branch_76:
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
