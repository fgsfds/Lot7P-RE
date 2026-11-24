bits 32

; Measure the DOS time-query loop iterations across one second.
calibrate_delay:
    push ebx
    push ecx
    push edx
    push esi
    mov ah, 0x2c
    int 0x21
    xor eax, eax
    mov al, dh
    mov ebx, eax
.wait_next_second:
    mov ah, 0x2c
    int 0x21
    xor eax, eax
    mov al, dh
    cmp ebx, eax
    je short .wait_next_second
    xor esi, esi
    mov bl, al
.measure_second:
    mov ah, 0x2c
    int 0x21
    inc esi
    cmp bl, dh
    je short .measure_second
    mov dword [DELAY_ITERATIONS_PER_SECOND], esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
