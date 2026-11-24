bits 32

; Free task list.
; Two stack dwords supply the by-value list head/tail. Free nodes, clear those argument slots, and RET 8.
; Preserve the saved EFLAGS/CLI/POPFD sequence.
free_task_list:
    push ebx
    push edx
    pushfd
    pop eax
    cli
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, dword [esp + 0xc]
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
    db 0x33, 0xd2 ; xor edx, edx (load-form encoding)
    push eax
    popfd
    mov dword [esp + 0xc], edx
    mov dword [esp + 0x10], edx
    pop edx
    pop ebx
    ret 8
    nop
