bits 32

; Create task.
; EAX: callback, EDX: frequency, EBX: priority, ECX: callback data. Allocate and insert a 20h-byte inactive node.
create_task:
    push esi
    push edi
    push ebp
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    db 0x8b, 0xfa ; mov edi, edx (load-form encoding)
    db 0x8b, 0xf3 ; mov esi, ebx (load-form encoding)
    mov eax, 0x20
    call ALLOCATE_MEMORY
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    test eax, eax
    je short .return
    cmp byte [TASK_TIMER_INSTALLED], 0
    jne short .calculate_period
    call INITIALIZE_TASK_TIMER
.calculate_period:
    mov eax, 0x12305e
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    sar edx, 0x1f
    idiv edi
    mov dword [ebx + 8], ebp
    mov dword [ebx + 0xc], ecx
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cmp eax, dword [TASK_TIMER_DIVISOR]
    jge short .store_period
    call PROGRAM_TASK_TIMER
.store_period:
    mov dword [ebx + 0x10], edx
    mov dword [ebx + 0x14], 0
    mov dword [ebx + 0x1c], 0
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    mov dword [ebx + 0x18], esi
    call INSERT_TASK_SORTED
.return:
    db 0x8b, 0xc3 ; mov eax, ebx (load-form encoding)
    pop ebp
    pop edi
    pop esi
    ret
    lea eax, [eax]
