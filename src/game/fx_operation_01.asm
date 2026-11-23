bits 32

; Dispatch sound-effect operation 01 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_01_block:
    dd CODE_BASE + .branch_36
    dd CODE_BASE + .branch_36
    dd CODE_BASE + .branch_60
    dd CODE_BASE + .branch_74
    dd CODE_BASE + .branch_74
    dd CODE_BASE + .branch_56
    dd CODE_BASE + .branch_36
    dd CODE_BASE + .branch_6a
.branch_20:
    push ebx
    push edx
    mov eax, dword [FX_DEVICE]
    xor edx, edx
    cmp eax, 7
    ja short .branch_74
    jmp dword cs:[eax*4 + FX_OPERATION_01_TABLE]
.branch_36:
    call FUNCTION_2A770
    mov edx, eax
    test eax, eax
    je short .branch_83
    mov ebx, 3
    mov edx, 0xffffffff
    mov dword [FX_ERROR], ebx
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_56:
    call FUNCTION_2B1B0
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_60:
    call FUNCTION_28CF0
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_6a:
    call FUNCTION_2B4DC
    mov eax, edx
    pop edx
    pop ebx
    ret
.branch_74:
    mov dword [FX_ERROR], 2
    mov edx, 0xffffffff
.branch_83:
    mov eax, edx
    pop edx
    pop ebx
    ret

fx_operation_01 equ fx_operation_01_block + 32
