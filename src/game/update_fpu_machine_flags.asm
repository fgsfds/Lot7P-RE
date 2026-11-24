bits 32

; Update the extender floating-point machine flags.
update_fpu_machine_flags:
    db 0x33, 0xdb ; xor ebx, ebx (original register encoding)
    lea edx, [STATE_3378]
    mov ax, 0x2535
    int 0x21
    db 0x33, 0xc9 ; xor ecx, ecx (original register encoding)
    mov cx, word [SAVED_MACHINE_FLAGS]
    mov dword [STATE_3378], ecx
    inc ebx
    int 0x21
    ret
