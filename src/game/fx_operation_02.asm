bits 32

; Dispatch sound-effect operation 02 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_02_block:
    dd CODE_BASE + .branch_37
    dd CODE_BASE + .branch_37
    dd CODE_BASE + .branch_4b
    dd CODE_BASE + .branch_5f
    dd CODE_BASE + .branch_5f
    dd CODE_BASE + .branch_41
    dd CODE_BASE + .branch_37
    dd CODE_BASE + .branch_55
.branch_20:
    push ebx
    push edx
    mov ebx, dword [FX_DEVICE]
    xor edx, edx
    cmp ebx, 7
    ja short .branch_5f
    jmp dword cs:[ebx*4 + FX_OPERATION_02_TABLE]
.branch_37:
    call FUNCTION_2A504
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_41:
    call FUNCTION_2B144
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_4b:
    call FUNCTION_28C58
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_55:
    call FUNCTION_2B440
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_5f:
    mov dword [FX_ERROR], 2
    mov edx, 0xffffffff
    mov eax, edx
    pop edx
    pop ebx
    ret
    nop

fx_operation_02 equ fx_operation_02_block + 32
