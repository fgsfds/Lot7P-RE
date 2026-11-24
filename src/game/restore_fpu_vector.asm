bits 32

; Restore the saved emulation vector and machine control flags.
restore_fpu_vector:
    mov cl, 7
    mov ax, 0x2504
    mov edx, dword [SAVED_FPU_VECTOR_OFFSET]
    push ds
    mov ds, word [SAVED_FPU_VECTOR_SELECTOR]
    int 0x21
    pop ds
    cmp byte [DOS_EXTENDER_KIND], 3
    jl short .branch_26
    call UPDATE_FPU_FLAGS
    jmp short .branch_39
.branch_26:
    mov ecx, cr0
    and ecx, 0xfffffff9
    mov dx, word [SAVED_MACHINE_FLAGS]
    db 0x66, 0xb, 0xca ; or cx, dx (original register encoding)
    mov cr0, ecx
.branch_39:
    ret
