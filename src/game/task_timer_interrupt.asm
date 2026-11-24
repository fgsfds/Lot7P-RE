bits 32

; Task timer interrupt.
; Save general registers and DS/ES/FS/GS, clear DF, dispatch tasks, and accumulate BIOS ticks.
; Preserve saved-handler chaining, PIC acknowledgement, and the IRETD frame.
task_timer_interrupt:
    pushad
    push ds
    push es
    push fs
    push gs
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    cld
    call LOAD_DATA_SELECTOR
    call RUN_TASK_CALLBACKS
    mov eax, dword [TASK_TIMER_DIVISOR]
    add dword [BIOS_TICK_ACCUMULATOR], eax
    cmp dword [BIOS_TICK_ACCUMULATOR], strict dword 0xffff
    jle short .acknowledge_pic
    and dword [BIOS_TICK_ACCUMULATOR], strict dword 0xffff
    mov dx, word [SAVED_TIMER_VECTOR_SELECTOR]
    mov eax, dword [SAVED_TIMER_VECTOR_OFFSET]
    call CALL_SAVED_INTERRUPT
.acknowledge_pic:
    mov edx, 0x20
    mov al, 0x20
    out dx, al
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
