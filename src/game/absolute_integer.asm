bits 32

; Return the absolute value of EAX; retain the machine result for INT_MIN.
absolute_integer:
    test eax, eax
    jge short .done
    neg eax
.done:
    ret
