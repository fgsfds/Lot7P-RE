bits 32

; Dispatch a music operation and retain backend-result error translation.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
music_operation_04_block:
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_35
    dd CODE_BASE + .branch_57
    dd CODE_BASE + .branch_57
.branch_20:
    push ebx
    mov ebx, eax
    mov eax, dword [MUSIC_DEVICE]
    cmp eax, 7
    ja short .branch_57
    jmp dword cs:[eax*4 + MUSIC_OPERATION_04_TABLE]
.branch_35:
    call FUNCTION_2BB60
    mov eax, ebx
    call FUNCTION_2BBB8
    test eax, eax
    je short .branch_67
    mov ebx, 3
    mov eax, 0xfffffffe
    mov dword [MUSIC_ERROR], ebx
    pop ebx
    ret
.branch_57:
    mov edx, 2
    mov eax, 0xfffffffe
    mov dword [MUSIC_ERROR], edx
.branch_67:
    pop ebx
    ret
    lea eax, [byte eax + 0]

music_operation_04 equ music_operation_04_block + 32
