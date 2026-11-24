bits 32

; Bind context callbacks and delegate control-word setup.
bind_fpu_runtime:
    cmp byte [FPU_PRESENT], 0
    je short .branch_1d
    mov dword [STATE_3774], CODE_36959
    mov dword [STATE_3778], CODE_3695E
.branch_1d:
    movzx eax, word [FPU_CONTROL_WORD]
    jmp near FUNCTION_3AC7C
