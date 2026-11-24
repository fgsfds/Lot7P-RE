bits 32

; Music driver operation at original retail campaign entry 0x34050; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_34050:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 4
    mov edi, dword [ebp + 0xc]
    mov esi, eax
    mov byte [ebp - 0xc], dl
    pushfw
    cli
    mov eax, esi
    call FUNCTION_35B9D
    mov edx, eax
    test eax, eax
    je short .branch_29
    popfw
    mov eax, edx
    jmp near .branch_a6
.branch_29:
    call FUNCTION_35BE8
    call FUNCTION_35530
    xor eax, eax
    mov al, byte [ebp - 0xc]
    cmp byte [eax + STATE_32AC], 0
    jne short .branch_51
    popfw
    mov eax, 2
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 8
.branch_51:
    mov byte [STATE_F5DAC], al
    xor eax, eax
    mov al, bl
    cmp byte [eax + STATE_32AC], 0
    jne short .branch_73
    popfw
    mov eax, 2
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 8
.branch_73:
    mov byte [STATE_F5DAB], bl
    mov al, byte [ebp + 8]
    mov byte [STATE_F5DA9], cl
    xor edx, edx
    mov byte [STATE_F5DAA], al
    mov dl, byte [STATE_F5DAB]
    xor eax, eax
    mov al, byte [STATE_F5DAC]
    call FUNCTION_34020
    mov eax, edi
    call FUNCTION_34580
    popfw
    xor eax, eax
.branch_a6:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 8
    nop
