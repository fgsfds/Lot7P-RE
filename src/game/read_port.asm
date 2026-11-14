bits 32

read_port:
    push edx
    mov edx, eax
    sub eax, eax
    in al, dx
    pop edx
    ret
