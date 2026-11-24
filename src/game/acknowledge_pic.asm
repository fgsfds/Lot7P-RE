bits 32

; Acknowledge the slave PIC when required and then the master PIC.
acknowledge_pic:
    push ebp
    mov ebp, esp
    push edx
    cmp ax, strict word 7
    jbe short .branch_19
    mov edx, 0x20
    mov eax, 0xa0
    call WRITE_PORT_BYTE
.branch_19:
    mov edx, 0x20
    mov eax, edx
    call WRITE_PORT_BYTE
    lea esp, [ebp - 4]
    pop edx
    pop ebp
    ret
