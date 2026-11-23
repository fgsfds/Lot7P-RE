bits 32

; Split the supplied handle into SI:DI and invoke DPMI 0502h.
; EAX: allocation handle, split into SI:DI. Preserve the alternate MOV encoding.
free_dpmi_block:
    push esi
    push edi
    shld esi, eax, 0x10
    db 0x66, 0x8b, 0xf8 ; mov di, ax (load-form encoding)
    mov ax, 0x502
    int 0x31
    pop edi
    pop esi
    ret
