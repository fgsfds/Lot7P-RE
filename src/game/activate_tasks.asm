bits 32

; Activate tasks.
; Mark all queued tasks active while preserving incoming EFLAGS.
activate_tasks:
    push edx
    pushfd
    pop eax
    cli
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    mov eax, dword [TASK_HEAD]
    test eax, eax
    je short .restore_flags
.activate_node:
    mov dword [eax + 0x1c], 1
    mov eax, dword [eax]
    test eax, eax
    jne short .activate_node
.restore_flags:
    db 0x8b, 0xc2 ; mov eax, edx (load-form encoding)
    push eax
    popfd
    pop edx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
