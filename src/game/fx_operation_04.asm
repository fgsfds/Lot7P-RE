bits 32

; Dispatch sound-effect operation 04 and preserve device-specific result and error handling.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
fx_operation_04_block:
    dd CODE_BASE + .branch_32
    dd TABLE_TARGET_1
    dd TABLE_TARGET_2
    dd CODE_BASE + .branch_44
    dd CODE_BASE + .branch_44
    dd TABLE_TARGET_5
    dd TABLE_TARGET_6
    dd CODE_BASE + .branch_44
.branch_20:
    mov eax, dword [FX_DEVICE]
    cmp eax, 7
    ja short .branch_4a
    jmp dword cs:[eax*4 + FX_OPERATION_04_TABLE]
.branch_32:
    call FUNCTION_27374
    test eax, eax
    je near FUNCTION_2A4FE
    jmp near FUNCTION_270D4
.branch_44:
    mov eax, 0xff
    ret
.branch_4a:
    xor eax, eax
    ret
    lea eax, [byte eax + 0]

fx_operation_04 equ fx_operation_04_block + 32
