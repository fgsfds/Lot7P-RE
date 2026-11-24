bits 32

; Save the floating-point context through EAX, retaining WAIT instructions.
save_fpu_context:
    wait
    fnsave dword [eax]
    wait
    ret
