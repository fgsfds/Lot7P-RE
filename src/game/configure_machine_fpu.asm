bits 32

; Configure machine floating-point flags for the emulation path.
configure_machine_fpu:
    db 0x33, 0xdb ; xor ebx, ebx (original register encoding)
    lea edx, [STATE_3378]
    mov ax, 0x2535
    int 0x21
    or dword [STATE_3378], 4
    and dword [STATE_3378], 0xfffffffd
    inc ebx
    int 0x21
    ret
