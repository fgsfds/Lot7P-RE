bits 32

; Tail-delegate music operation 01, retaining its alignment instruction.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
music_operation_01:
    jmp near FUNCTION_2BB50
    lea eax, [byte eax + 0]
