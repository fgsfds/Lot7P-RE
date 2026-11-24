bits 32

; Return the runtime DOS error storage address.
dos_error_address:
    mov eax, DOS_ERROR_VALUE
    ret
