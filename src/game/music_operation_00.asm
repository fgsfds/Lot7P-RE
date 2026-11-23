bits 32

; Tail-delegate music operation 00, retaining its alignment instruction.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
music_operation_00:
    jmp near FUNCTION_2BB18
    lea eax, [byte eax + 0]
