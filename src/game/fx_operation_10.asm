bits 32

; Dispatch sound-effect operation 10 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_10_block:
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_42
    dd CODE_BASE + .branch_50
    dd CODE_BASE + .branch_50
    dd CODE_BASE + .branch_3b
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_49
.branch_20:
    push edx
    mov edx, dword [FX_DEVICE]
    cmp edx, 7
    ja short .branch_50
    jmp dword cs:[edx*4 + FX_OPERATION_10_TABLE]
.branch_34:
    call FUNCTION_29917
    pop edx
    ret
.branch_3b:
    call FUNCTION_2A974
    pop edx
    ret
.branch_42:
    call FUNCTION_28C34
    pop edx
    ret
.branch_49:
    call FUNCTION_2B41C
    pop edx
    ret
.branch_50:
    xor eax, eax
    pop edx
    ret

fx_operation_10 equ fx_operation_10_block + 32
