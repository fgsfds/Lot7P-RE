bits 32

; Write the low byte of EDX to the port supplied in EAX.
; EAX: port, EDX: value. Preserve EBX and ECX; AL receives the value before OUT.
write_port_byte:
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    mov edx, eax
    mov al, cl
    out dx, al
    pop ecx
    pop ebx
    ret
