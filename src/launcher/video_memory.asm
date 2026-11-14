bits 16
org 0x12be

%define copy_far_memory 0x31f6
%define far_strlen 0x3df3

%define screen_columns 0x1370

%define retrace_sync 0x1372

%define screen_origin 0x1373

%define video_segment 0x1375

; Convert 1-based window coordinates to a far pointer to a text cell.
screen_cell:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov al, [screen_columns]
    mov ah, 0x0
    mov dx, [bp + 0x4]
    dec dx
    imul dx
    push ax
    mov ax, [screen_origin]
    pop dx
    db 0x03, 0xc2 ; add ax, dx
    mov dx, [bp + 0x6]
    dec dx
    db 0x03, 0xc2 ; add ax, dx
    shl ax, 1
    mov dx, [video_segment]
    pop bp
    ret word 0x4

; Move text words, synchronizing accesses with the video adapter when required.
move_screen_words:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2
    push si
    push di
    mov al, [retrace_sync]
    mov ah, 0x0
    mov [bp - 0x2], ax
    push ds
    mov cx, [bp + 0x4]
    jcxz restore_move_state
    les di, word [bp + 0xa]
    lds si, word [bp + 0x6]
    cld
    db 0x3b, 0xf7 ; cmp si, di
    jnc short copy_words
    db 0x8b, 0xc1 ; mov ax, cx
    dec ax
    shl ax, 1
    db 0x03, 0xf0 ; add si, ax
    db 0x03, 0xf8 ; add di, ax
    std
copy_words:
    cmp word [bp - 0x2], 0x0
    jnz short sync_video
    rep movsw
    jmp short restore_move_state
sync_video:
    mov dx, 0x3da
    mov ax, es
    mov bx, ds
    db 0x3b, 0xc3 ; cmp ax, bx
    jz short move_within_video
copy_to_video:
    cli
wait_end_retrace:
    in al, dx
    ror al, 1
    jc short wait_end_retrace
wait_retrace:
    in al, dx
    ror al, 1
    jnc short wait_retrace
    movsw
    sti
    loop copy_to_video
    jmp short restore_move_state
move_within_video:
    cli
wait_read_end:
    in al, dx
    ror al, 1
    jc short wait_read_end
wait_read_retrace:
    in al, dx
    ror al, 1
    jnc short wait_read_retrace
    lodsw
    sti
    db 0x8b, 0xd8 ; mov bx, ax
wait_write_end:
    in al, dx
    ror al, 1
    jc short wait_write_end
wait_write_retrace:
    in al, dx
    ror al, 1
    jnc short wait_write_retrace
    db 0x8b, 0xc3 ; mov ax, bx
    stosw
    sti
    loop move_within_video
restore_move_state:
    cld
    pop ds
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xa

; Copy a far string and return a pointer to its terminating NUL.
copy_string_end:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push word [bp + 0xc]
    push word [bp + 0xa]
    nop
    push cs
    call far_strlen
    pop cx
    pop cx
    db 0x8b, 0xf0 ; mov si, ax
    inc ax
    push ax
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call copy_far_memory
    add sp, 0xa
    mov dx, [bp + 0x8]
    mov ax, [bp + 0x6]
    db 0x03, 0xc6 ; add ax, si
    pop si
    pop bp
    retf
