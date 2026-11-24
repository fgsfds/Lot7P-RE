bits 32

; Integer digits.
; Explicit base-36 digit sequence and NUL; accessed through a code-object relocation.
integer_digits:
    db '0123456789abcdefghijklmnopqrstuvwxyz', 0
