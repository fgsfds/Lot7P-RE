bits 32

; Voice support operation at original retail campaign entry 0x35d18; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35d18:
    push ebp
    mov ebp, esp
    push esi
    mov esi, eax
    xor si, ax
    shr esi, 0x10
    mov word [STATE_F5DCE], si
    mov word [STATE_F5DCC], ax
    mov dword [STATE_F5DD0], edx
    mov eax, dword [ebp + 8]
    mov word [STATE_F5DDD], ax
    xor edx, edx
    mov dword [STATE_F5DD4], edx
    mov dword [STATE_F5DD8], edx
    mov dl, cl
    mov ah, byte [ebp + 8]
    or dl, 4
    test ah, 1
    je short .branch_85
    test cl, 4
    jne short .branch_5c
    cmp byte [STATE_F5DA9], 4
    jb short .branch_5c
    mov eax, ebx
    call FUNCTION_35A80
    mov cl, dl
    mov ebx, eax
.branch_5c:
    xor eax, eax
    mov edx, 0x42
    mov ax, word [VOICE_REGISTER_PORT]
    shr ebx, 4
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, bx
    call FUNCTION_25F7E
    jmp short .branch_97
.branch_85:
    cmp byte [STATE_F5DAA], 4
    jb short .branch_97
    mov eax, ebx
    call FUNCTION_35A80
    mov cl, dl
.branch_97:
    or cl, 0x21
    mov byte [STATE_F5DDC], cl
    xor eax, eax
    mov ax, word [ebp + 8]
    call FUNCTION_35EE4
    lea esp, [ebp - 4]
    pop esi
    pop ebp
    ret 4
    nop
