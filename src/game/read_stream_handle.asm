bits 32

; Read a raw DOS handle and translate carry errors.
read_stream_handle:
    push ecx
    mov ecx, ebx
    mov bx, ax
    mov ah, 0x3f
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov edx, eax
    test eax, eax
    jge short .done
    movzx eax, ax
    call SET_DOS_ERROR
.done:
    pop ecx
    ret
