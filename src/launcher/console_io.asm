bits 16
org 0x1fab

%define set_errno 0x700
%define screen_cell 0x12be
%define echo_character 0x225c
%define move_video_words 0x23ad
%define validate_rectangle 0x23e9
%define key_pending 0x13b4
%define pending_key 0x13b5

; Read a byte from the DOS console or the runtime pushback slot.
getch:
    cmp byte [key_pending], 0x0
    jz short read_dos_key
    mov byte [key_pending], 0x0
    mov al, [pending_key]
    jmp short return_key
read_dos_key:
    mov ax, 0x700
    int byte 0x21
return_key:
    mov ah, 0x0
    retf
getche:
    pop ax
    push cs
    push ax
    push si
    cmp byte [key_pending], 0x0
    jz short echo_dos_key
    push cs
    call getch
    db 0x8b, 0xf0 ; mov si, ax
    jmp short return_echoed_key
echo_dos_key:
    push cs
    call getch
    db 0x8b, 0xf0 ; mov si, ax
    push ax
    nop
    push cs
    call echo_character
    pop cx
return_echoed_key:
    db 0x8b, 0xc6 ; mov ax, si
    pop si
    retf
ungetch:
    pop ax
    push cs
    push ax
    push bp
    db 0x8b, 0xec ; mov bp, sp
    cmp byte [key_pending], 0x0
    jz short save_pending_key
    mov ax, 0xffff
    jmp short return_ungetch
save_pending_key:
    mov byte [key_pending], 0x1
    mov al, [bp + 0x6]
    mov [pending_key], al
    mov ah, 0x0
return_ungetch:
    pop bp
    retf

; Copy a rectangle of character and attribute words to the screen.
put_text:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2
    push si
    push di
    mov di, [bp + 0x6]
    mov si, [bp + 0x8]
    push di
    push si
    push word [bp + 0xa]
    push word [bp + 0xc]
    call validate_rectangle
    db 0x0b, 0xc0 ; or ax, ax
    jnz short put_text_width
    db 0x33, 0xc0 ; xor ax, ax
    jmp short restore_put_frame
put_text_width:
    mov ax, [bp + 0xa]
    db 0x2b, 0xc7 ; sub ax, di
    inc ax
    mov [bp - 0x2], ax
    jmp short check_put_row
put_text_row:
    push word [bp + 0x10]
    push word [bp + 0xe]
    push di
    push si
    call screen_cell
    push dx
    push ax
    push word [bp - 0x2]
    call move_video_words
    mov ax, [bp - 0x2]
    shl ax, 1
    add [bp + 0xe], ax
    inc si
check_put_row:
    cmp si, [bp + 0xc]
    jng short put_text_row
    mov ax, 0x1
restore_put_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

; Copy a screen rectangle to a caller-supplied buffer.
get_text:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2
    push si
    push di
    mov di, [bp + 0x6]
    mov si, [bp + 0x8]
    push di
    push si
    push word [bp + 0xa]
    push word [bp + 0xc]
    call validate_rectangle
    db 0x0b, 0xc0 ; or ax, ax
    jnz short get_text_width
    db 0x33, 0xc0 ; xor ax, ax
    jmp short restore_get_frame
get_text_width:
    mov ax, [bp + 0xa]
    db 0x2b, 0xc7 ; sub ax, di
    inc ax
    mov [bp - 0x2], ax
    jmp short check_get_row
get_text_row:
    push di
    push si
    call screen_cell
    push dx
    push ax
    push word [bp + 0x10]
    push word [bp + 0xe]
    push word [bp - 0x2]
    call move_video_words
    mov ax, [bp - 0x2]
    shl ax, 1
    add [bp + 0xe], ax
    inc si
check_get_row:
    cmp si, [bp + 0xc]
    jng short get_text_row
    mov ax, 0x1
restore_get_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
ioctl_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ds
    lds dx, word [bp + 0xa]
    mov ah, 0x44
    mov al, [bp + 0x8]
    mov bx, [bp + 0x6]
    mov cx, [bp + 0xe]
    int byte 0x21
    pop ds
    jc short report_ioctl_error
    cmp word [bp + 0x8], 0x0
    jnz short keep_ioctl_result
    db 0x8b, 0xc2 ; mov ax, dx
    jmp short return_ioctl
keep_ioctl_result:
    jmp short return_ioctl
report_ioctl_error:
    push ax
    call set_errno
return_ioctl:
    pop bp
    retf
keyboard_ready:
    cmp byte [key_pending], 0x0
    jz short check_dos_input
    mov ax, 0x1
    jmp short return_key_ready
check_dos_input:
    mov ah, 0xb
    int byte 0x21
    cbw
return_key_ready:
    retf
