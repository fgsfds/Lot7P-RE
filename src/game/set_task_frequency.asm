bits 32

; Set task frequency.
; EAX: task, EDX: frequency. Preserve signed division by the frequency and timer recomputation.
set_task_frequency:
    push ebx
    push ecx
    push esi
    db 0x8b, 0xc8 ; mov ecx, eax (load-form encoding)
    db 0x8b, 0xf2 ; mov esi, edx (load-form encoding)
    pushfd
    pop eax
    cli
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, 0x12305e
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    sar edx, 0x1f
    idiv esi
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cmp eax, dword [TASK_TIMER_DIVISOR]
    jge short .store_period
    call PROGRAM_TASK_TIMER
.store_period:
    mov dword [ecx + 0x10], edx
    call RETIME_TASK_TIMER
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    push eax
    popfd
    pop esi
    pop ecx
    pop ebx
    ret
