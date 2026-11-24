bits 32

; Music driver operation at original retail campaign entry 0x34388; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_34388:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov dx, word [STATE_F5DA2]
    test dl, 1
    jne short .branch_18
    mov eax, 5
    jmp short .branch_5b
.branch_18:
    mov edx, dword [STATE_32A8]
    dec edx
    mov dword [STATE_32A8], edx
    jne short .branch_59
    pushfw
    cli
    call FUNCTION_34100
    call FUNCTION_33F20
    mov dl, byte [STATE_F5DAB]
    xor eax, eax
    mov al, byte [STATE_F5DAC]
    call FUNCTION_34000
    popfw
    mov bx, word [STATE_F5DA2]
    and bl, 0xfe
    mov word [STATE_F5DA2], bx
.branch_59:
    xor eax, eax
.branch_5b:
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
