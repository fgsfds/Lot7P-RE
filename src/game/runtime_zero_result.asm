bits 32

; Return zero in EAX.
runtime_zero_result:
.branch_0:
    xor eax, eax
    ret
