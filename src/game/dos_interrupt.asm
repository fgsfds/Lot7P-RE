bits 32

; Save default segment registers and execute a software interrupt.
dos_interrupt:
    push ecx
    push ebp
    mov ebp, esp
    sub esp, 0xc
    mov ecx, eax
    lea eax, [ebp - 0xc]
    call SAVE_SEGMENT_REGISTERS
    mov eax, ecx
    lea ecx, [ebp - 0xc]
    call DOS_INTERRUPT_SEGMENTS
    leave
    pop ecx
    ret
