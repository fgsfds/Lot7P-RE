bits 32

; Signed integer to ascii.
; EAX: bit pattern, EDX: destination, EBX: base. Emit a minus only for negative decimal input.
; Preserve the NEG bit pattern for the most-negative input and delegate unsigned magnitude conversion.
signed_integer_to_ascii:
    push ecx
    mov ecx, edx
    cmp ebx, 0xa
    jne short .convert_magnitude
    test eax, eax
    jge short .convert_magnitude
    neg eax
    mov byte [edx], 0x2d
    inc edx
.convert_magnitude:
    call UNSIGNED_INTEGER_TO_ASCII
    mov eax, ecx
    pop ecx
    ret
