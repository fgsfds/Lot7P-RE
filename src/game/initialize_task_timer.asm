bits 32

; Initialize task timer.
; Initialize queue/counters and install vector 8 once; register the exit callback once.
initialize_task_timer:
    push ebx
    push ecx
    push edx
    cmp byte [TASK_TIMER_INSTALLED], 0
    jne short .return
    db 0x33, 0xd2 ; xor edx, edx (load-form encoding)
    mov dword [TASK_HEAD], edx
    db 0x33, 0xdb ; xor ebx, ebx (load-form encoding)
    mov dword [TASK_TAIL], ebx
    mov dword [TASK_TIMER_DIVISOR], 0x10000
    mov dword [BIOS_TICK_ACCUMULATOR], ebx
    mov eax, 8
    mov ebx, TASK_TIMER_IRQ_ENTRY
    call GET_INTERRUPT_VECTOR
    mov ecx, cs
    mov word [SAVED_TIMER_VECTOR_SELECTOR], dx
    mov dword [SAVED_TIMER_VECTOR_OFFSET], eax
    mov eax, 8
    mov dl, 1
    call SET_INTERRUPT_VECTOR
    mov dh, byte [TIMER_EXIT_REGISTERED]
    mov byte [TASK_TIMER_INSTALLED], dl
    test dh, dh
    jne short .return
    mov eax, TASK_TIMER_SHUTDOWN_ENTRY
    call REGISTER_EXIT_CALLBACK
    mov byte [TIMER_EXIT_REGISTERED], dl
.return:
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [eax]
