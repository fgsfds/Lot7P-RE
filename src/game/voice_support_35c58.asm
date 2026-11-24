bits 32

; Read a word from EAX port and return it zero-extended, preserving EDX.
voice_support_35c58:
    push edx
    mov edx, eax
    sub eax, eax
    in ax, dx
    pop edx
    ret
