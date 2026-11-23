bits 32

; Tail-delegate music operation 02, retaining its alignment instruction.
; Numbered operation names mark unresolved backend semantics; preserve the complete
; device-specific register, stack-cleanup, error-code, and alignment behavior.
music_operation_02:
    jmp near FUNCTION_2BB20
    lea eax, [byte eax + 0]
