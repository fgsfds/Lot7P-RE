bits 32

; Music driver operation at original retail campaign entry 0x34000; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_34000:
    push ebp
    mov ebp, esp
    push ebx
    mov ebx, eax
    mov eax, edx
    cmp ebx, edx
    je short .branch_11
    call FUNCTION_36EA4
.branch_11:
    mov eax, ebx
    call FUNCTION_36EA4
    lea esp, [ebp - 4]
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
