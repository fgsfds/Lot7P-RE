bits 32

; Check stack allocation through the stack argument; preserve both RET 4 entries.
stack_probe:
    xchg dword [esp + 4], eax
    call CHECK_STACK_LIMIT
    mov eax, dword [esp + 4]
    ret 4
    ret 4
