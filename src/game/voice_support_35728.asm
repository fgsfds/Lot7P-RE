bits 32

; Voice support operation at original retail campaign entry 0x35728; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35728:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    pushfw
    cli
    inc dword [STATE_32F8]
    xor eax, eax
    mov ax, word [STATE_32D6]
    call FUNCTION_23650
    mov edx, eax
    mov ecx, eax
    test al, 3
    je short .branch_6c
    xor eax, eax
    mov ax, word [STATE_32E0]
    call FUNCTION_23650
    mov ebx, eax
    test dl, 1
    je short .branch_47
    cmp dword [STATE_3320], 0
    je short .branch_47
    call dword [STATE_3320]
.branch_47:
    test cl, 2
    je short .branch_6c
    xor eax, eax
    mov ax, word [STATE_32E2]
    call FUNCTION_23650
    cmp dword [STATE_3324], 0
    je short .branch_6c
    mov edx, eax
    mov eax, ebx
    call dword [STATE_3324]
.branch_6c:
    dec dword [STATE_32F8]
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
