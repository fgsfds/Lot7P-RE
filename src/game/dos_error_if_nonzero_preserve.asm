bits 32

; Retain EAX if EDX is zero, otherwise branch to DOS-error translation.
dos_error_if_nonzero_preserve:
    test edx, edx
    jne short SET_DOS_ERROR
    ret
