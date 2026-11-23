bits 32

; Read the port supplied in EAX and return the byte zero-extended.
; EAX: port. Preserve EDX and return a zero-extended byte in EAX.
read_port_byte:
    push edx
    mov edx, eax
    sub eax, eax
    in al, dx
    pop edx
    ret
