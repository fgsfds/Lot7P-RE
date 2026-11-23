bits 32

; Dispatch sound-effect operation 11 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_11_block:
    dd CODE_BASE + .branch_3c
    dd CODE_BASE + .branch_3c
    dd CODE_BASE + .branch_7e
    dd CODE_BASE + .branch_bc
    dd CODE_BASE + .branch_bc
    dd CODE_BASE + .branch_5f
    dd CODE_BASE + .branch_3c
    dd CODE_BASE + .branch_9d
.branch_20:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [FX_DEVICE]
    cmp edx, 7
    ja near .branch_bc
    jmp dword cs:[edx*4 + FX_OPERATION_11_TABLE]
.branch_3c:
    call FUNCTION_29977
    test eax, eax
    je near .branch_c6
    mov edi, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], edi
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_5f:
    call FUNCTION_2A9AC
    test eax, eax
    je short .branch_c6
    mov ecx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_7e:
    call FUNCTION_288D8
    test eax, eax
    je short .branch_c6
    mov esi, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], esi
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_9d:
    call FUNCTION_2B224
    test eax, eax
    je short .branch_c6
    mov ebx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_bc:
    mov dword [FX_ERROR], 2
.branch_c6:
    xor eax, eax
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)

fx_operation_11 equ fx_operation_11_block + 32
