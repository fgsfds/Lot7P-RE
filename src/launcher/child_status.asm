bits 16
org 0x4116

%macro read_record 2
    push word [bp - 2]
    push word [bp - 4]
    push byte 1
    push byte %1
    push ss
    lea ax, [bp - %2]
    push ax
    call 0:0x2d4e
    add sp, byte 12
%endmacro

; Read the status byte from SETUP.dat, or return 9 if it cannot be opened.
read_setup_status:
    push bp
    db 0x8b, 0xec       ; mov bp, sp
    sub sp, byte 0x32
    cmp [0x12fc], sp
    ja short .stack_ok
    call 0:0x276f
.stack_ok:
    mov ax, [0x1038]
    mov [bp - 10], ax
    mov ax, [0x103a]
    mov [bp - 8], ax
    mov ax, [0x103c]
    mov [bp - 6], ax
    push ds
    push strict word 0x1061
    push ds
    push strict word 0x1057
    call 0:0x2c25
    add sp, byte 8
    mov [bp - 2], dx
    mov [bp - 4], ax
    db 0x0b, 0xc2       ; or ax, dx
    jne short .read
    jmp near .missing

.read:
    read_record 0x17, 0x32
    %rep 9
        read_record 0x27, 0x32
    %endrep
    read_record 6, 10
    push word [bp - 2]
    push word [bp - 4]
    call 0:0x2887
    add sp, byte 4
    mov al, [bp - 6]
    mov ah, 0
    leave
    retf

.missing:
    mov ax, 9
    leave
    retf
    leave
    retf
