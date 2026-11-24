bits 32

; Load a stack double, call the exponential entry, and pop eight argument bytes.
floating_exp_stack:
    fld qword [esp + 4]
    call FLOATING_EXPONENTIAL
    ret 8
