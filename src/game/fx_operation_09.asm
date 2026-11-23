bits 32

; Dispatch sound-effect operation 09 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_09_block:
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_61
    dd CODE_BASE + .branch_86
    dd CODE_BASE + .branch_86
    dd CODE_BASE + .branch_57
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_96
.branch_20:
    push ecx
    push esi
    mov ecx, eax
    mov esi, dword [FX_DEVICE]
    xor eax, eax
    cmp esi, 7
    ja short .branch_86
    jmp dword cs:[esi*4 + FX_OPERATION_09_TABLE]
.branch_39:
    mov eax, ecx
    call FUNCTION_29C68
    test eax, eax
    je short .branch_96
    mov ecx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop esi
    pop ecx
    ret
.branch_57:
    mov eax, ecx
    call FUNCTION_2AB24
    pop esi
    pop ecx
    ret
.branch_61:
    mov edx, 0xff
    mov eax, ecx
    sub edx, ebx
    call FUNCTION_289A8
    test eax, eax
    je short .branch_96
    mov ebx, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    pop esi
    pop ecx
    ret
.branch_86:
    mov edx, 2
    mov eax, 0xffffffff
    mov dword [FX_ERROR], edx
.branch_96:
    pop esi
    pop ecx
    ret
    lea eax, [byte eax + 0]

fx_operation_09 equ fx_operation_09_block + 32
