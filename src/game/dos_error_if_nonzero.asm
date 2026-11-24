bits 32

; Return zero when EDX is zero, otherwise enter the preserving DOS-error path.
dos_error_if_nonzero:
    test edx, edx
    jne short FUNCTION_2E969
    xor eax, eax
    ret
