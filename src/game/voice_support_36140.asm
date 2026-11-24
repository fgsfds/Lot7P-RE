bits 32

; Voice support operation at original retail campaign entry 0x36140; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_36140:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov ah, 1
    xor edx, edx
    mov byte [STATE_36EE], ah
    mov dword [STATE_F5F6C], edx
    xor edx, edx
    jmp short .branch_38
.branch_19:
    xor ebx, ebx
    mov bx, dx
    lea eax, [ebx*4]
    sub eax, ebx
    xor ebx, ebx
    mov dword [eax*4 + STATE_F5DEC], ebx
    inc edx
    mov dword [eax*4 + STATE_F5DF0], ebx
.branch_38:
    cmp dx, word [STATE_F5DA0]
    jb short .branch_19
    xor eax, eax
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
