bits 32

; Report stack overflow and terminate through the fatal-error entry.
stack_overflow:
    mov eax, STACK_OVERFLOW_MESSAGE
    mov edx, 1
    jmp near REPORT_FATAL_ERROR
