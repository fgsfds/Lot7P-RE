bits 32

; Dispatch sound-effect operation 12 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_12_block:
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_76
    dd CODE_BASE + .branch_6c
    dd CODE_BASE + .branch_6c
    dd CODE_BASE + .branch_50
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_76
.branch_20:
    push ebx
    push ecx
    mov eax, dword [FX_DEVICE]
    cmp eax, 7
    ja short .branch_6c
    jmp dword cs:[eax*4 + FX_OPERATION_12_TABLE]
.branch_34:
    call FUNCTION_29940
    test eax, eax
    je short .branch_76
    mov ecx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop ecx
    pop ebx
    ret
.branch_50:
    call FUNCTION_2A9E8
    test eax, eax
    je short .branch_76
    mov ebx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    pop ecx
    pop ebx
    ret
.branch_6c:
    mov dword [FX_ERROR], 2
.branch_76:
    xor eax, eax
    pop ecx
    pop ebx
    ret

fx_operation_12 equ fx_operation_12_block + 32
