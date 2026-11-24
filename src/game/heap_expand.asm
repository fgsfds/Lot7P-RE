bits 32

; Return zero for the heap expansion callback.
heap_expand:
    xor eax, eax
    ret
