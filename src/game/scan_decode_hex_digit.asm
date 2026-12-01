bits 32
; Complete scanner digit decoder: 0..15, or 16 for a non-digit.
scan_decode_hex_digit:
    cmp eax, 0x30
    jl short .fold_case
    cmp eax, 0x39
    jg short .fold_case
    sub eax, 0x30
    ret
.fold_case:
    call LOWERCASE_BYTE
    cmp eax, 0x61
    jl short .not_digit
    cmp eax, 0x66
    jg short .not_digit
    sub eax, 0x57
    ret
.not_digit:
    mov eax, 0x10
    ret
