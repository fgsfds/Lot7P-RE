bits 32

; Voice support operation at original retail campaign entry 0x357a4; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_357a4:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    xor eax, eax
    cli
    mov ax, word [STATE_32D6]
    call FUNCTION_23650
    mov edx, eax
    mov bl, byte [STATE_F5DAB]
    cmp bl, byte [STATE_F5DAC]
    je short .branch_27
    and al, 0xfc
    mov edx, eax
.branch_27:
    test dl, 3
    je short .branch_31
    call FUNCTION_35728
.branch_31:
    mov eax, edx
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
