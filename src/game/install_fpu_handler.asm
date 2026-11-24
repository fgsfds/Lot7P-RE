bits 32

; Install the x87/emulation handler for the detected DOS extender.
install_fpu_handler:
    mov byte [FPU_KIND], 3
    mov byte [FPU_HANDLER_INSTALLED], 1
    smsw word [SAVED_MACHINE_FLAGS]
    and word [SAVED_MACHINE_FLAGS], 6
    sub esp, 8
    sidt [esp]
    mov ebx, dword [esp + 2]
    add ebx, 0x38
    add esp, 8
    cmp byte [DIRECT_IDT_ACCESS], 0
    je short .branch_50
    call BUILD_FPU_GATE
    mov es, word [FLAT_DATA_SELECTOR]
    mov dword es:[ebx], edx
    mov dword es:[ebx + 4], ecx
    call CONFIGURE_MACHINE_FPU
    jmp short .branch_c7
.branch_50:
    cmp byte [DOS_EXTENDER_KIND], 0
    jne short .branch_73
    mov ax, 0x2507
    push ds
    mov ecx, cs
    mov ds, ecx
    lea edx, [FPU_EMULATION_HANDLER]
    int 0x21
    pop ds
    mov al, 4
    mov ah, 0xf3
    int 0x21
    jmp short .branch_c7
.branch_73:
    cmp byte [DOS_EXTENDER_KIND], 9
    jne short .branch_9b
    call BUILD_FPU_GATE
    mov dword [ebx], edx
    mov dword [ebx + 4], ecx
    mov eax, 0xe02
    mov ebx, 4
    mov ecx, dword [STATE_1C60]
    call dword [ecx + 0x30]
    jmp short .branch_c7
.branch_9b:
    cmp byte [DOS_EXTENDER_KIND], 1
    jne short .branch_b4
    mov dx, word [STATE_1C64]
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    call FUNCTION_379AD
    jmp short .branch_c7
.branch_b4:
    db 0x66, 0x2b, 0xd2 ; sub dx, dx (original register encoding)
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    call FUNCTION_379AD
    cmp al, 1
    je short .branch_c7
    call INSTALL_FPU_VECTOR
.branch_c7:
    ret
