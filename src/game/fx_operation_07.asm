bits 32

; Dispatch sound-effect operation 07 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_07_block:
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_9c
    dd CODE_BASE + .branch_e2
    dd CODE_BASE + .branch_e2
    dd CODE_BASE + .branch_76
    dd CODE_BASE + .branch_48
    dd CODE_BASE + .branch_bf
.branch_20:
    push esi
    push edi
    push ebp
    mov esi, ebx
    mov edi, ecx
    mov ebx, dword [esp + 0x14]
    mov ecx, dword [esp + 0x18]
    mov ebp, dword [FX_DEVICE]
    cmp ebp, 7
    ja near .branch_e2
    shl ebp, 2
    jmp dword cs:[ebp + FX_OPERATION_07_TABLE]
.branch_48:
    push ecx
    push ebx
    mov ebp, dword [esp + 0x18]
    push ebp
    mov ecx, edi
    mov ebx, esi
    call FUNCTION_2A090
    cmp eax, -1
    jne near .branch_f1
    mov dword [FX_ERROR], 3
    mov eax, 0xfffffffe
    pop ebp
    pop edi
    pop esi
    ret 0xc
.branch_76:
    push ecx
    push ebx
    mov ecx, esi
    xor ebx, ebx
    call FUNCTION_2AED4
    cmp eax, -1
    jne short .branch_f1
    mov ebx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    pop ebp
    pop edi
    pop esi
    ret 0xc
.branch_9c:
    mov edx, ebx
    mov ebx, esi
    call FUNCTION_28A9C
    test eax, eax
    jge short .branch_f1
    mov ecx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    pop ebp
    pop edi
    pop esi
    ret 0xc
.branch_bf:
    mov edx, ebx
    mov ebx, ecx
    call FUNCTION_2B398
    test eax, eax
    jge short .branch_f1
    mov edx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], edx
    pop ebp
    pop edi
    pop esi
    ret 0xc
.branch_e2:
    mov dword [FX_ERROR], 2
    mov eax, 0xffffffff
.branch_f1:
    pop ebp
    pop edi
    pop esi
    ret 0xc
    nop

fx_operation_07 equ fx_operation_07_block + 32
