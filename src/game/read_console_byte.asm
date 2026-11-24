bits 32

; Patched editions: consume a cached console byte, or use DOS direct input.
%if PATCHED
read_console_byte:
    mov eax, [CONSOLE_LOOKAHEAD]
    mov dword [CONSOLE_LOOKAHEAD], 0
    test eax, eax
    jne short .done
    mov ah, 8
    int 0x21
    movzx eax, al
.done:
    ret
%endif
