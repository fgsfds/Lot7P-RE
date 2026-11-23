bits 32

; Request A000h DOS paragraphs and return the resulting BX shifted by four.
; Preserve the original unconditional BX-based return; this routine does not inspect carry.
probe_dos_paragraphs:
    push ebx
    push edx
    mov ax, 0x100
    mov bx, 0xa000
    int 0x31
    movzx eax, bx
    shl eax, 4
    pop edx
    pop ebx
    ret
