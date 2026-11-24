bits 32

; Load two stack double arguments, call floating power, and pop sixteen argument bytes.
floating_power_stack:
    fld qword [esp + 0xc]
    fld qword [esp + 4]
    call FLOATING_POWER
    ret 0x10
