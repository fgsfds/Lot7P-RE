bits 32

; Round ST0 toward zero while restoring the x87 control word.
truncate_floating_integer:
    push eax
    wait
    fnstcw word [esp]
    wait
    push dword [esp]
    mov byte [esp + 1], 0x1f
    wait
    fldcw word [esp]
    frndint
    wait
    fldcw word [esp + 4]
    wait
    lea esp, [esp + 8]
    ret
