bits 32

; Voice support operation at original retail campaign entry 0x35c94; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35c94:
    push ebp
    mov ebp, esp
    push edx
    cmp byte [eax + STATE_32EE], 0
    jne short .branch_11
    mov al, 3
    jmp short .branch_1f
.branch_11:
    mov edx, eax
    mov eax, 1
    call FUNCTION_36B20
    xor al, al
.branch_1f:
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
    lea eax, [byte eax + 0]
