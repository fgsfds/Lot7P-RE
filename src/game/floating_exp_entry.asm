bits 32

; Alternate exponential entry with its own stack frame and shared continuation.
floating_exp_entry:
    push ebp
    db 0x8b, 0xec ; mov ebp, esp (original register encoding)
    sub esp, 0x10
    jmp short FUNCTION_36A1E
