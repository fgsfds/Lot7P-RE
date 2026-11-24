bits 32

; Return the runtime errno storage address.
errno_address:
    mov eax, ERRNO_VALUE
    ret
