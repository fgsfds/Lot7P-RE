bits 32

; Music driver operation at original retail campaign entry 0x33e20; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33e20:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ecx, eax
    mov eax, dword [STATE_32A4]
    call FUNCTION_2F3C3
    mov dword [STATE_F5D84], eax
    test eax, eax
    je near .branch_f8
    mov ebx, 0x10
    mov edx, STATE_F5D84
    call FUNCTION_37528
    mov word [ecx + 2], ax
    mov eax, dword [STATE_F5D84]
    cmp byte [eax], 0x2c
    jne short .branch_42
    inc eax
    mov dword [STATE_F5D84], eax
.branch_42:
    mov ebx, 0xa
    mov edx, STATE_F5D84
    mov eax, dword [STATE_F5D84]
    call FUNCTION_37528
    mov byte [ecx + 7], al
    mov eax, dword [STATE_F5D84]
    cmp byte [eax], 0x2c
    jne short .branch_69
    inc eax
    mov dword [STATE_F5D84], eax
.branch_69:
    mov ebx, 0xa
    mov edx, STATE_F5D84
    mov eax, dword [STATE_F5D84]
    call FUNCTION_37528
    mov byte [ecx + 6], al
    mov eax, dword [STATE_F5D84]
    cmp byte [eax], 0x2c
    jne short .branch_90
    inc eax
    mov dword [STATE_F5D84], eax
.branch_90:
    mov ebx, 0xa
    mov edx, STATE_F5D84
    mov eax, dword [STATE_F5D84]
    call FUNCTION_37528
    mov byte [ecx + 4], al
    mov eax, dword [STATE_F5D84]
    cmp byte [eax], 0x2c
    jne short .branch_b7
    inc eax
    mov dword [STATE_F5D84], eax
.branch_b7:
    mov ebx, 0xa
    mov edx, STATE_F5D84
    mov eax, dword [STATE_F5D84]
    call FUNCTION_37528
    mov dx, word [ecx + 2]
    mov byte [ecx + 5], al
    test dx, dx
    je short .branch_f6
    cmp byte [ecx + 6], 0
    je short .branch_f6
    cmp byte [ecx + 7], 0
    je short .branch_f6
    cmp byte [ecx + 4], 0
    je short .branch_f6
    cmp byte [ecx + 5], 0
    je short .branch_f6
    mov eax, 1
    jmp short .branch_f8
.branch_f6:
    xor eax, eax
.branch_f8:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
