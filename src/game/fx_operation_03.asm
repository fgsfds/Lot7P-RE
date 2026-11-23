bits 32

; Dispatch sound-effect operation 03 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_03_block:
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_47
    dd CODE_BASE + .branch_50
    dd CODE_BASE + .branch_60
    dd CODE_BASE + .branch_60
    dd CODE_BASE + .branch_59
    dd CODE_BASE + .branch_47
    dd CODE_BASE + .branch_60
.branch_20:
    push edx
    mov edx, eax
    mov eax, dword [FX_DEVICE]
    cmp eax, 7
    ja short .branch_60
    jmp dword cs:[eax*4 + FX_OPERATION_03_TABLE]
.branch_35:
    call FUNCTION_27374
    test eax, eax
    je short .branch_47
    mov eax, edx
    call FUNCTION_27178
    pop edx
    ret
.branch_47:
    mov eax, edx
    call FUNCTION_2A4C8
    pop edx
    ret
.branch_50:
    mov eax, edx
    call FUNCTION_28A68
    pop edx
    ret
.branch_59:
    mov eax, edx
    call FUNCTION_2ABD0
.branch_60:
    pop edx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)

fx_operation_03 equ fx_operation_03_block + 32
