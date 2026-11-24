bits 32

; Music runtime operation at original retail campaign entry 0x320a8; preserve channel fields, callbacks, and record ordering.
music_operation_320a8:
    push ebp
    mov ebp, esp
    call FUNCTION_37378
    mov esp, ebp
    pop ebp
    ret
