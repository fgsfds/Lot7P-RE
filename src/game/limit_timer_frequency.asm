bits 32

; Limit timer frequency.
; Use the original 12305Eh constant and signed division; only shorten the current timer period.
limit_timer_frequency:
    push ebx
    push edx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, 0x12305e
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    sar edx, 0x1f
    idiv ebx
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cmp eax, dword [TASK_TIMER_DIVISOR]
    jge short .return
    call PROGRAM_TASK_TIMER
.return:
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    pop edx
    pop ebx
    ret
