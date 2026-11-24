bits 32

; Patched editions: report cached console input or query DOS input status.
%if PATCHED
console_input_available:
    cmp dword [CONSOLE_LOOKAHEAD], 0
    je short .query_dos
    mov eax, 1
    ret
.query_dos:
    mov ah, 0xb
    int 0x21
    cbw
    cwde
    ret
    db 0 ; Align the following delay thunk.
%endif
