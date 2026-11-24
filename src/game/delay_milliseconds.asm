bits 32

; Scale milliseconds by the calibrated iteration count and poll DOS time in a busy loop.
delay_milliseconds:
    push ebx
    push ecx
    push edx
    push esi
    test eax, eax
    je short .done
    imul eax, dword [DELAY_ITERATIONS_PER_SECOND]
    mov esi, 0x3e8
    xor edx, edx
    add eax, strict dword 0x1f4
    div esi
    mov esi, eax
    test eax, eax
    jne short .begin_delay
    inc esi
.begin_delay:
    xor eax, eax
    mov bl, al
.delay_loop:
    mov ah, 0x2c
    int 0x21
    cmp bl, dh
    dec esi
    jne short .delay_loop
.done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
