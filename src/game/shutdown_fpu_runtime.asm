bits 32

; Restore the floating-point machine state and vector for the active extender.
shutdown_fpu_runtime:
    cmp byte [FPU_HANDLER_INSTALLED], 1
    je short .branch_a
    ret
.branch_a:
    push ecx
    push ebx
    push edx
    mov al, byte [DOS_EXTENDER_KIND]
    cmp byte [DIRECT_IDT_ACCESS], 0
    je short .branch_22
    call UPDATE_FPU_FLAGS
    jmp short .branch_6f
.branch_22:
    cmp al, 9
    jne short .branch_3b
    mov eax, 0xe02
    mov ebx, 0
    mov ecx, dword [STATE_1C60]
    call dword [ecx + 0x30]
    jmp short .branch_6f
.branch_3b:
    cmp al, 0
    jne short .branch_4b
    mov ax, word [SAVED_MACHINE_FLAGS]
    mov ah, 0xf3
    int 0x21
    jmp short .branch_6f
.branch_4b:
    cmp al, 1
    jne short .branch_5f
    mov dx, word [STATE_1C64]
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    call FUNCTION_37A7E
    jmp short .branch_6f
.branch_5f:
    db 0x2b, 0xd2 ; sub edx, edx (original register encoding)
    call FUNCTION_37A7E
    cmp al, 1
    je short .branch_6f
    call RESTORE_FPU_VECTOR
.branch_6f:
    mov byte [FPU_HANDLER_INSTALLED], 0
    pop edx
    pop ebx
    pop ecx
    ret
