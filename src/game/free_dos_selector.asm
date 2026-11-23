bits 32

; Release a DOS-memory selector through DPMI 0101h.
; AX: allocation selector. DX receives the selector before DPMI 0101h.
free_dos_selector:
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (load-form encoding)
    mov ax, 0x101
    int 0x31
    ret
