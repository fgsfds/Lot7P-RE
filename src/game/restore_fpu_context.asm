bits 32

; Restore the floating-point context through EAX.
restore_fpu_context:
    frstor dword [eax]
    wait
    ret
