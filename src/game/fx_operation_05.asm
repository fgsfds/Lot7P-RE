bits 32

; Dispatch sound-effect operation 05 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_05_block:
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_58
    dd CODE_BASE + .branch_77
    dd CODE_BASE + .branch_77
    dd CODE_BASE + .branch_87
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_87
.branch_20:
    push esi
    push edi
    mov esi, eax
    mov edi, dword [FX_DEVICE]
    xor eax, eax
    cmp edi, 7
    ja short .branch_77
    jmp dword cs:[edi*4 + FX_OPERATION_05_TABLE]
.branch_39:
    mov eax, esi
    call FUNCTION_29B90
    cmp eax, -1
    jne short .branch_87
    mov ecx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop edi
    pop esi
    ret
.branch_58:
    mov eax, esi
    call FUNCTION_289A8
    cmp eax, -1
    jne short .branch_87
    mov ebx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    pop edi
    pop esi
    ret
.branch_77:
    mov edx, 2
    mov eax, 0xffffffff
    mov dword [FX_ERROR], edx
.branch_87:
    pop edi
    pop esi
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)

fx_operation_05 equ fx_operation_05_block + 32
