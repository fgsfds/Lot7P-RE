bits 32

; Return the current stack distance from the recorded lower limit.
available_stack_bytes:
    mov eax, esp
    sub eax, dword [STACK_BOTTOM]
    ret
