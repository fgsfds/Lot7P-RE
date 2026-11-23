bits 32

; Acknowledge the master PIC, restore interrupt registers and selectors, and return with IRETD.
; Shared tail expects GS/FS/ES/DS followed by the PUSHAD frame on the stack.
acknowledge_audio_interrupt:
    mov edx, 0x20
    mov eax, edx
    out dx, al
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
