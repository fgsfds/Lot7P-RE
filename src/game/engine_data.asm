; Shared engine and audio initialization data.
bits 16

%macro profile_label 1
    db %1
    %strlen label_length %1
    times 19 - label_length db ' '
    db 0
%endmacro

profile_label "Game code"
profile_label "Room calculations"
profile_label "Sorting"
profile_label "Hline calculations"
profile_label "Vline calculations"
profile_label "Hline drawing"
profile_label "Vline drawing"
profile_label "Mask calc/draw"
profile_label "Screen copying"
profile_label "Disk access"

times 28 db 0
db 10, 5, 1, 8
dd 0
dw 319, 199, 320, 200

; Initial grayscale ramp and the nonzero entries of the second palette.
%assign shade 0
%rep 16
    db shade, shade, shade
    %assign shade shade + 8
%endrep
dw 0x100, 320
times 65 db 0
db 42, 0, 42, 0, 0, 42, 42, 42, 0, 0, 42, 0
db 42, 42, 21, 0, 42, 42, 42, 21, 21, 21, 21, 21
db 63, 21, 63, 21, 21, 63, 63, 63, 21, 21, 63, 21
db 63, 63, 63, 21, 63, 63, 63
dw 0, -1, 1
db 0, 1, 2, 8, 9, 10, 16, 17, 18, 0, 0

; Twelve note periods with the octave encoded in bits 10 and above.
%assign octave 0
%rep 5
    dw 0x956 + octave, 0x96b + octave, 0x982 + octave, 0x998 + octave
    dw 0x9b0 + octave, 0x9ca + octave, 0x9e5 + octave, 0xa02 + octave
    dw 0xa20 + octave, 0xa41 + octave, 0xa63 + octave, 0xa87 + octave
    %assign octave octave + 0x400
%endrep
dw 0x956 + octave
times 23 db 0

; Real-mode serial ISR image. The state offsets are relative to CS in the
; installed handler, which has a prefix before this entry point.
serial_interrupt:
    push ax
    push bx
    push ecx
    push dx
.poll:
    mov dx, [cs:0x8]
    add dx, byte 2
    in al, dx
    and al, 7
    db 0x8a, 0xe0                   ; mov ah, al
    cmp ah, 2
    je near .transmit
    cmp ah, 4
    je near .receive
    jmp near .check_interrupt
.transmit:
    mov dx, [cs:0x8]
    mov cl, [cs:0xa]
.next_transmit:
    sub cl, 1
    js near .check_interrupt
    cmp byte [cs:0xb], 1
    jl near .transmit_buffer
    je near .transmit_control
    mov al, 0x81
    jmp short .send_control
    nop
.transmit_control:
    mov al, [cs:0xc]
.send_control:
    out dx, al
    dec byte [cs:0xb]
    jmp short .next_transmit
.transmit_buffer:
    mov bx, [cs:0x4]
    cmp bx, [cs:0x6]
    je near .check_interrupt
    mov al, [cs:bx + 0x1180]
    out dx, al
    inc bx
    and bx, 0xfff
    mov [cs:0x4], bx
    jmp short .next_transmit
.receive:
    mov dx, [cs:0x8]
    in al, dx
    mov bx, [cs:0x2]
    mov [cs:bx + 0x180], al
    inc bx
    and bx, 0xfff
    mov [cs:0x2], bx
    cmp al, 0x7e
    jne near .check_receive
    mov ecx, [cs:0x11]
    mov [cs:0xd], ecx
.check_receive:
    cmp byte [cs:0xa], 0x10
    jne near .check_interrupt
    add dx, byte 5
    in al, dx
    test al, 1
    jnz short .receive
.check_interrupt:
    test ah, 1
    jz near .poll
    mov al, 0x20
    out 0x20, al
    pop dx
    pop ecx
    pop bx
    pop ax
    iret

times 0xae db 0
dd 120 << 8, 120 << 8
dw 0
dd 0x100, 0x7fff
times 6 db 0
dw 10
times 0x10 db 0
