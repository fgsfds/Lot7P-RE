bits 32

; Allocate a DPMI memory block with 0501h and combine the SI:DI handle into EAX.
; EAX: byte count. Return the SI:DI allocation handle in EAX; carry is not tested.
; Explicit register-load opcode bytes retain the original alternate MOV encoding.
allocate_dpmi_block:
    push ebx
    push esi
    push edi
    shld ebx, eax, 0x10
    db 0x66, 0x8b, 0xc8 ; mov cx, ax (load-form encoding)
    mov ax, 0x501
    int 0x31
    shrd eax, edi, 0x10
    shrd eax, esi, 0x10
    pop edi
    pop esi
    pop ebx
    ret
