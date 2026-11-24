bits 32

; Save and install the emulation interrupt vector.
install_fpu_vector:
    mov cl, 7
    mov ax, 0x2502
    int 0x21
    mov dword [SAVED_FPU_VECTOR_OFFSET], ebx
    mov word [SAVED_FPU_VECTOR_SELECTOR], es
    cmp byte [DOS_EXTENDER_KIND], 3
    mov cl, 7
    mov ax, 0x2504
    push ds
    push cs
    pop ds
    jl short .branch_36
    lea edx, [CODE_37E50]
    int 0x21
    pop ds
    call CONFIGURE_MACHINE_FPU
    jmp short .branch_4b
.branch_36:
    lea edx, [FPU_EMULATION_HANDLER]
    int 0x21
    pop ds
    mov ecx, cr0
    or ecx, 4
    and ecx, 0xfffffffd
    mov cr0, ecx
.branch_4b:
    ret
