bits 32

; Base-36 digit alphabet used by the following integer conversion helper.
scan_integer_digits:
    db '0123456789abcdefghijklmnopqrstuvwxyz', 0
