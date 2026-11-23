bits 32

; Dispatch sound-effect operation 08 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_08_block:
    dd CODE_BASE + .branch_5a
    dd CODE_BASE + .branch_5a
    dd CODE_BASE + .branch_b2
    dd CODE_BASE + .branch_100
    dd CODE_BASE + .branch_100
    dd CODE_BASE + .branch_85
    dd CODE_BASE + .branch_5a
    dd CODE_BASE + .branch_da
.branch_20:
    push esi
    push edi
    push ebp
    sub esp, 8
    mov edi, dword [esp + 0x18]
    mov esi, ecx
    mov ecx, dword [esp + 0x1c]
    mov ebp, dword [FX_DEVICE]
    cmp ebp, 7
    ja near .branch_100
    shl ebp, 2
    mov dword [esp], ebp
    mov ebp, 0xff
    sub ebp, esi
    mov dword [esp + 4], ebp
    mov ebp, dword [esp]
    jmp dword cs:[ebp + FX_OPERATION_08_TABLE]
.branch_5a:
    push ecx
    push edi
    mov ecx, esi
    call FUNCTION_2A218
    cmp eax, -1
    jne near .branch_10f
    mov esi, 3
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], esi
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_85:
    push ecx
    push edi
    mov ecx, dword [esp + 0xc]
    call FUNCTION_2AED4
    cmp eax, -1
    jne near .branch_10f
    mov ebx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ebx
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_b2:
    mov edx, dword [esp + 4]
    mov ebx, edi
    call FUNCTION_28A9C
    test eax, eax
    jge short .branch_10f
    mov ecx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], ecx
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_da:
    mov edx, edi
    mov ebx, ecx
    call FUNCTION_2B398
    test eax, eax
    jge short .branch_10f
    mov edx, 1
    mov eax, 0xfffffffe
    mov dword [FX_ERROR], edx
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_100:
    mov dword [FX_ERROR], 2
    mov eax, 0xffffffff
.branch_10f:
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8

fx_operation_08 equ fx_operation_08_block + 32
