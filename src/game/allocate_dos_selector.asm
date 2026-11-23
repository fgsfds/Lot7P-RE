bits 32

; Round bytes to paragraphs and return a DPMI 0100h selector or zero on carry.
; EAX: byte count. Return zero-extended DX on success or zero on carry.
allocate_dos_selector:
    push ebx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    add ebx, 0xf
    shr ebx, 4
    mov ax, 0x100
    int 0x31
    jb short .failed
    movzx eax, dx
    jmp short .return
.failed:
    db 0x33, 0xc0 ; xor eax, eax (load-form encoding)
.return:
    pop ebx
    ret
