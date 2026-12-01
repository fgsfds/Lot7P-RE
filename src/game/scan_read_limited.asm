bits 32
; Complete bounded scanner callback helper; the zero limit still decrements.
scan_read_limited:
    push edx
    mov edx, eax
    mov eax, dword [eax + 0xc]
    dec dword [edx + 0xc]
    test eax, eax
    je short .failed
    mov eax, edx
    call dword [edx]
    test byte [edx + 0x10], 2
    je short .done
.failed:
    mov eax, 0xffffffff
.done:
    pop edx
    ret
