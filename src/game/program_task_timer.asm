bits 32

; Program task timer.
; EAX: divisor. Clamp the programmed period to 1..FFFFh or 10000h and retain the original PIT writes.
; Restore the incoming EFLAGS after programming channel zero.
program_task_timer:
    push ebx
    push edx
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    pushfd
    pop eax
    cli
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    test edx, edx
    jle short .default_divisor
    cmp edx, strict dword 0x10000
    jge short .default_divisor
    mov dword [TASK_TIMER_DIVISOR], edx
    jmp short .program_pit
.default_divisor:
    mov dword [TASK_TIMER_DIVISOR], 0x10000
.program_pit:
    mov edx, 0x43
    mov al, 0x36
    out dx, al
    mov eax, dword [TASK_TIMER_DIVISOR]
    mov edx, 0x40
    out dx, al
    mov eax, dword [TASK_TIMER_DIVISOR]
    sar eax, 8
    out dx, al
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    push eax
    popfd
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
