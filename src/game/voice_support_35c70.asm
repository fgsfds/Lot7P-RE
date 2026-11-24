bits 32

; Voice support operation at original retail campaign entry 0x35c70; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35c70:
    push ebp
    mov ebp, esp
    push edx
    cmp byte [eax + STATE_32EE], 0
    jne short .branch_11
    mov al, 3
    jmp short .branch_1c
.branch_11:
    mov edx, eax
    xor eax, eax
    call FUNCTION_36B20
    xor al, al
.branch_1c:
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
