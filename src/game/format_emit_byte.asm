bits 32

; Emit DL through the formatter stream context and increment its output count.
format_emit_byte:
    push ebx
    mov ebx, eax
    mov eax, edx
    mov edx, dword [ebx]
    call WRITE_TEXT_BYTE
    inc dword [ebx + 0x10]
    pop ebx
    ret
