bits 32

; Retime task timer.
; Find the minimum queued period with interrupts disabled; reprogram only when it changes.
retime_task_timer:
    push ebx
    push edx
    push esi
    pushfd
    pop eax
    cli
    mov edx, 0x10000
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, dword [TASK_HEAD]
    test eax, eax
    je short .check_divisor
.visit_node:
    mov esi, dword [eax + 0x10]
    db 0x3b, 0xd6 ; cmp edx, esi (load-form encoding)
    jle short .next_node
    db 0x8b, 0xd6 ; mov edx, esi (load-form encoding)
.next_node:
    mov eax, dword [eax]
    test eax, eax
    jne short .visit_node
.check_divisor:
    cmp edx, dword [TASK_TIMER_DIVISOR]
    je short .restore_flags
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    call PROGRAM_TASK_TIMER
.restore_flags:
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    push eax
    popfd
    pop esi
    pop edx
    pop ebx
    ret
