bits 32

; Music driver operation at original retail campaign entry 0x34020; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_34020:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov esi, eax
    mov ebx, CODE_37580
    mov ecx, cs
    call FUNCTION_36E0C
    cmp esi, edx
    je short .branch_26
    mov ebx, CODE_375FC
    mov ecx, cs
    mov eax, edx
    call FUNCTION_36E0C
.branch_26:
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
