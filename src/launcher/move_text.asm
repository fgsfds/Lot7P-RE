bits 16
org 0x21bf

%define screen_cell 0x12be
%define console_output 0x1391
%define move_video_words 0x23ad
%define validate_rectangle 0x23e9

; Move a text rectangle, choosing traversal order to handle overlapping rows.
move_text:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x4
    push si
    push di
    mov si, [bp + 0x8]
    mov di, [bp + 0xc]
    push word [bp + 0x6]
    push si
    push word [bp + 0xa]
    push di
    call validate_rectangle
    db 0x0b, 0xc0 ; or ax, ax
    jz short invalid_rectangle
    push word [bp + 0xe]
    push word [bp + 0x10]
    mov ax, [bp + 0xa]
    sub ax, [bp + 0x6]
    mov dx, [bp + 0xe]
    db 0x03, 0xd0 ; add dx, ax
    push dx
    db 0x8b, 0xc7 ; mov ax, di
    db 0x2b, 0xc6 ; sub ax, si
    mov dx, [bp + 0x10]
    db 0x03, 0xd0 ; add dx, ax
    push dx
    call validate_rectangle
    db 0x0b, 0xc0 ; or ax, ax
    jnz short choose_row_order
invalid_rectangle:
    db 0x33, 0xc0 ; xor ax, ax
    jmp short restore_move_frame
choose_row_order:
    db 0x8b, 0xd6 ; mov dx, si
    mov [bp - 0x2], di
    mov word [bp - 0x4], 0x1
    cmp si, [bp + 0x10]
    jnl short start_move
    db 0x8b, 0xd7 ; mov dx, di
    mov [bp - 0x2], si
    mov word [bp - 0x4], 0xffff
start_move:
    db 0x8b, 0xfa ; mov di, dx
    jmp short check_move_row
move_text_row:
    push word [bp + 0xe]
    db 0x8b, 0xc7 ; mov ax, di
    db 0x2b, 0xc6 ; sub ax, si
    mov dx, [bp + 0x10]
    db 0x03, 0xd0 ; add dx, ax
    push dx
    call screen_cell
    push dx
    push ax
    push word [bp + 0x6]
    push di
    call screen_cell
    push dx
    push ax
    mov ax, [bp + 0xa]
    sub ax, [bp + 0x6]
    inc ax
    push ax
    call move_video_words
    add di, [bp - 0x4]
check_move_row:
    mov ax, [bp - 0x2]
    add ax, [bp - 0x4]
    db 0x3b, 0xc7 ; cmp ax, di
    jnz short move_text_row
    mov ax, 0x1
restore_move_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
echo_character:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ss
    lea ax, [bp + 0x6]
    push ax
    mov ax, 0x1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    call console_output
    pop bp
    retf
convert_float_argument:
    jmp word near [0x13c0]
