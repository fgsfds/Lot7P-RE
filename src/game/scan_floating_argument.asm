bits 32

; Delegate floating-input conversion and store the x87 result.
scan_floating_argument:
    push ebx
    mov ebx, edx
    xor edx, edx
    call FUNCTION_3B1B2
    fstp qword [ebx]
    pop ebx
    ret
