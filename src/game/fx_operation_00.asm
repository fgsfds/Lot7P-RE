bits 32

; Dispatch sound-effect operation 00 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_00_block:
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_a8
    dd CODE_BASE + .branch_e7
    dd CODE_BASE + .branch_e7
    dd CODE_BASE + .branch_88
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_c7
.branch_20:
    push esi
    push edi
    mov edi, edx
    mov edx, ecx
    mov ecx, dword [esp + 0xc]
    mov dword [FX_DEVICE], eax
    xor esi, esi
    mov dword [FX_CONFIGURATION_VALUE], ecx
    cmp eax, 7
    ja near .branch_e7
    jmp dword cs:[eax*4 + FX_OPERATION_00_TABLE]
.branch_48:
    xor ecx, ecx
    cmp ebx, 2
    jne short .branch_54
    mov ecx, 1
.branch_54:
    cmp edx, 0x10
    jne short .branch_5c
    or cl, 2
.branch_5c:
    mov edx, dword [FX_CONFIGURATION_VALUE]
    mov ebx, edi
    call FUNCTION_2A50A
    test eax, eax
    je near .branch_f7
    mov edi, 3
    mov esi, 0xffffffff
    mov dword [FX_ERROR], edi
    mov eax, esi
    pop edi
    pop esi
    ret 4
.branch_88:
    call FUNCTION_2B14C
    test eax, eax
    je short .branch_f7
    mov ecx, 1
    mov esi, 0xffffffff
    mov dword [FX_ERROR], ecx
    mov eax, esi
    pop edi
    pop esi
    ret 4
.branch_a8:
    call FUNCTION_28C60
    test eax, eax
    je short .branch_f7
    mov dword [FX_ERROR], 3
    mov esi, 0xffffffff
    mov eax, esi
    pop edi
    pop esi
    ret 4
.branch_c7:
    call FUNCTION_2B448
    test eax, eax
    je short .branch_f7
    mov ebx, 3
    mov esi, 0xffffffff
    mov dword [FX_ERROR], ebx
    mov eax, esi
    pop edi
    pop esi
    ret 4
.branch_e7:
    mov edx, 2
    mov esi, 0xffffffff
    mov dword [FX_ERROR], edx
.branch_f7:
    mov eax, esi
    pop edi
    pop esi
    ret 4
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)

fx_operation_00 equ fx_operation_00_block + 32
