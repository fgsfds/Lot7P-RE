bits 32

; Voice support operation at original retail campaign entry 0x35cbc; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35cbc:
    push ebp
    mov ebp, esp
    mov byte [STATE_36EC], 1
    xor eax, eax
    mov al, byte [STATE_F5DA9]
    call FUNCTION_35C70
    test al, al
    je short .branch_23
    and eax, strict dword 0xff
    mov esp, ebp
    pop ebp
    ret
.branch_23:
    xor eax, eax
    mov al, byte [STATE_F5DAA]
    call FUNCTION_35C94
    test al, al
    je short .branch_3c
    and eax, strict dword 0xff
    mov esp, ebp
    pop ebp
    ret
.branch_3c:
    mov eax, CODE_35EE4
    call FUNCTION_355DC
    test eax, eax
    je short .branch_53
    mov eax, 8
    mov esp, ebp
    pop ebp
    ret
.branch_53:
    mov dword [STATE_336C], eax
    mov esp, ebp
    pop ebp
    ret
