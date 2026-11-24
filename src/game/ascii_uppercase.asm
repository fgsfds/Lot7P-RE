bits 32

; Uppercase ASCII letters a through z, preserving other EAX values.
ascii_uppercase:
    cmp eax, 0x61
    jl short .branch_d
    cmp eax, 0x7a
    jg short .branch_d
    sub eax, 0x20
.branch_d:
    ret
