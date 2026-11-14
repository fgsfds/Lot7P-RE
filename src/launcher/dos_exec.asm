bits 16
org 0x26b5

; DOS EXEC. The caller has prepared the parameter block and PSP filename.
    push bp
    push ds
    lea bx, [bp - 0xe]
    mov ds, [0x7b]
    mov dx, 0x80
    mov ax, 0x4b00
    push word [ss:0x2e]
    push word [ss:0x30]
    mov [cs:0x2642], ss
    mov [cs:0x2640], sp
    int 0x21

    cli
    mov ss, [cs:0x2642]
    mov sp, [cs:0x2640]
    sti
    pop word [ss:0x30]
    pop word [ss:0x2e]
    pop ds
    pop bp
    jnc short .get_exit_status
    push ax
    call 0x700
    jmp short .restore
.get_exit_status:
    mov ah, 0x4d
    int 0x21
.restore:
    pop es
    pop di
    pop ds
    pop si
    db 0x8b, 0xe5       ; mov sp, bp
    pop bp
    ret
