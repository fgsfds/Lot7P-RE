bits 32

; Invoke the math-error callback, emit the default diagnostic, and return the recorded x87 result.
runtime_math_error_callback:
.branch_0:
    push ebx
    push edx
    mov ebx, eax
    call dword [STATE_37D8]
    test eax, eax
    jne short .branch_5d
    mov eax, dword [ebx]
    mov edx, STATE_1CB8
    mov eax, dword [eax*4 + STATE_15B4]
    call FUNCTION_3B83D
    mov eax, STATE_1491
    mov edx, STATE_1CB8
    call FUNCTION_3B83D
    mov edx, STATE_1CB8
    mov eax, dword [ebx + 4]
    call FUNCTION_3B83D
    mov eax, 0xa
    mov edx, STATE_1CB8
    call FUNCTION_2E64E
    cmp dword [ebx], 1
    jne short .branch_58
    call FUNCTION_3B816
    jmp short .branch_5d
.branch_58:
    call FUNCTION_3B81D
.branch_5d:
    fld qword [ebx + 0x18]
    pop edx
    pop ebx
    ret
