bits 32

; Music runtime operation at original retail campaign entry 0x316c4; preserve channel fields, callbacks, and record ordering.
music_operation_316c4:
    push ebp
    mov ebp, esp
    mov word [eax + 0x1a], dx
    mov esp, ebp
    pop ebp
    ret
