bits 32

; Music engine operation at original retail campaign entry 0x32344; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_32344:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    mov esi, eax
    mov ecx, edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, edx
    shl ebx, 9
    sar eax, 1
    xor edx, edx
    add eax, ebx
    div ecx
    mov ebx, eax
    mov eax, esi
    shl ebx, 9
    shr eax, 1
    xor edx, edx
    add eax, ebx
    div esi
    mov ebx, eax
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, ebx
    lea esp, [ebp - 8]
    pop esi
    pop ecx
    pop ebp
    ret
    nop
