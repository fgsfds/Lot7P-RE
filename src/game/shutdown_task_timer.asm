bits 32

; Shutdown task timer.
; Restore timer/vector state and free queued nodes. MOVSD copies retain original ES/DF assumptions.
shutdown_task_timer:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10
    cmp byte [TASK_TIMER_INSTALLED], 0
    je short .return
    db 0x33, 0xc0 ; xor eax, eax (load-form encoding)
    lea edi, [esp + 8]
    call PROGRAM_TASK_TIMER
    mov eax, 8
    mov cx, word [SAVED_TIMER_VECTOR_SELECTOR]
    mov ebx, dword [SAVED_TIMER_VECTOR_OFFSET]
    mov esi, TASK_HEAD
    call SET_INTERRUPT_VECTOR
    movsd
    movsd
    db 0x8b, 0xfc ; mov edi, esp (load-form encoding)
    lea esi, [esp + 8]
    movsd
    movsd
    pushfd
    pop eax
    cli
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, dword [esp]
    test eax, eax
    je short .restore_flags
.release_node:
    mov edx, dword [eax]
    call RELEASE_MEMORY
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    test edx, edx
    jne short .release_node
.restore_flags:
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    db 0x32, 0xd2 ; xor dl, dl (load-form encoding)
    push eax
    popfd
    mov byte [TASK_TIMER_INSTALLED], dl
.return:
    add esp, 0x10
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
