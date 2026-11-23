bits 32

; Dispatch sound-effect operation 06 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_06_block:
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_81
    dd CODE_BASE + .branch_71
    dd CODE_BASE + .branch_71
    dd CODE_BASE + .branch_58
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_81
.branch_20:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, dword [FX_DEVICE]
    xor eax, eax
    cmp ecx, 7
    ja short .branch_71
    jmp dword cs:[ecx*4 + FX_OPERATION_06_TABLE]
.branch_39:
    mov eax, ebx
    call FUNCTION_29B20
    cmp eax, -1
    jne short .branch_81
    mov ecx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop ecx
    pop ebx
    ret
.branch_58:
    mov eax, ebx
    call FUNCTION_2AAC8
    cmp ebx, -1
    jne short .branch_81
    mov dword [FX_ERROR], 1
    pop ecx
    pop ebx
    ret
.branch_71:
    mov edx, 2
    mov eax, 0xffffffff
    mov dword [FX_ERROR], edx
.branch_81:
    pop ecx
    pop ebx
    ret

fx_operation_06 equ fx_operation_06_block + 32
