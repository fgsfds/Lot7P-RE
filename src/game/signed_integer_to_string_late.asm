bits 32

; Prefix negative decimal EAX values and delegate unsigned conversion.
signed_integer_to_string_late:
    push ecx
    mov ecx, edx
    cmp ebx, 0xa
    jne short .branch_12
    test eax, eax
    jge short .branch_12
    neg eax
    mov byte [edx], 0x2d
    inc edx
.branch_12:
    call FUNCTION_349C3
    mov eax, ecx
    pop ecx
    ret
