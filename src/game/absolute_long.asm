bits 32

; Long-integer entry with the same 32-bit absolute-value instructions.
absolute_long:
    test eax, eax
    jge short .done
    neg eax
.done:
    ret
