bits 32

; Store errno 9 and return -1.
invalid_argument_error:
    call ERRNO_ADDRESS
    mov dword [eax], 9
    mov eax, 0xffffffff
    ret
