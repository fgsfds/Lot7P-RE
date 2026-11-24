bits 32

; Build the protected-mode interrupt gate for the emulation handler.
build_fpu_interrupt_gate:
    lea ecx, [FPU_EMULATION_HANDLER]
    mov edx, cs
    shl edx, 0x10
    db 0x66, 0x8b, 0xd1 ; mov dx, cx (original register encoding)
    mov ecx, cs
    and cl, 3
    shl cx, 0xd
    or ch, 0x8e
    ret
