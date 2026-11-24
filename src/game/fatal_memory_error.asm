bits 32

; Enter fatal-error reporting with the runtime memory-error message.
fatal_memory_error:
    push edx
    mov eax, MEMORY_ERROR_MESSAGE
    mov edx, 1
    jmp near FUNCTION_25817
