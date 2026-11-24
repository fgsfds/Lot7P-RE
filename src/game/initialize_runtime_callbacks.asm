bits 32

; Install the two floating-format runtime callback pointers.
initialize_runtime_callbacks:
    mov dword [FLOAT_OUTPUT_CALLBACK], FLOAT_OUTPUT_HANDLER
    mov dword [FLOAT_INPUT_CALLBACK], FLOAT_INPUT_HANDLER
    ret
