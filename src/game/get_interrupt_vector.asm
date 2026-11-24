bits 32

; Get interrupt vector EAX through extender-specific or standard DOS services.
get_interrupt_vector:
    push ebx
    push ecx
    mov ebx, eax
    cmp byte [DOS_EXTENDER_KIND], 2
    jb short .standard_dos
    cmp byte [DOS_EXTENDER_KIND], 8
    ja short .standard_dos
    mov ax, 0x2502
    mov cl, bl
    jmp short .get_vector
.standard_dos:
    and ebx, strict dword 0xff
    or bh, 0x35
    xor cl, cl
    mov ax, bx
.get_vector:
    push es
    int 0x21
    mov edx, es
    pop es
    mov eax, ebx
    pop ecx
    pop ebx
    ret
