bits 32

; Write the low word of EDX to the port in EAX, preserving EBX.
write_port_word:
    push ebx
    mov ebx, edx
    mov edx, eax
    mov eax, ebx
    out dx, ax
    pop ebx
    ret
