bits 16
org 0x2706

%define exit_immediate 0x653
%define set_errno 0x700
%define bios_video 0x151a
%define spawn_worker 0x20f0
%define overlay_exec 0x180a
%define child_exec 0x2644
%define handle_count 0x1258
%define handle_flags 0x125a

; Dispatch the supported spawn modes to the common process launcher.
spawn:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ax, [bp + 0x6]
    db 0x0b, 0xc0 ; or ax, ax
    jz short spawn_wait
    cmp ax, strict word 0x2
    jz short spawn_overlay
    jmp short invalid_spawn_mode
spawn_wait:
    mov ax, 0x1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push ss
    lea ax, [bp + 0xc]
    push ax
    push word [bp + 0xa]
    push word [bp + 0x8]
    mov ax, child_exec
invoke_spawn:
    push ax
    call spawn_worker
    add sp, byte 0x10
    jmp short return_spawn
spawn_overlay:
    mov ax, 0x1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push ss
    lea ax, [bp + 0xc]
    push ax
    push word [bp + 0xa]
    push word [bp + 0x8]
    mov ax, overlay_exec
    jmp short invoke_spawn
invalid_spawn_mode:
    mov word [0x7f], 0x13
    mov ax, 0xffff
return_spawn:
    pop bp
    retf

stack_message:
    db "Stack overflow!", 13, 10, "$"

stack_overflow:
    mov bx, ds
    mov ax, cs
    mov ds, ax
    mov dx, stack_message
    mov ah, 0x9
    int byte 0x21
    mov ds, bx
    jmp near exit_immediate
read_cursor:
    mov ah, 0x3
    mov bh, 0x0
    call bios_video
    db 0x8b, 0xc2 ; mov ax, dx
    ret
get_window_column:
    call read_cursor
    mov ah, 0x0
    mov dl, [0x1368]
    mov dh, 0x0
    db 0x2b, 0xc2 ; sub ax, dx
    inc ax
    retf
get_window_row:
    call read_cursor
    mov cl, 0x8
    shr ax, cl
    mov ah, 0x0
    mov dl, [0x1369]
    mov dh, 0x0
    db 0x2b, 0xc2 ; sub ax, dx
    inc ax
    retf
file_attributes:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ds
    mov cx, [bp + 0xc]
    mov ah, 0x43
    mov al, [bp + 0xa]
    lds dx, word [bp + 0x6]
    int byte 0x21
    pop ds
    jc short attribute_error
    xchg ax, cx
    jmp short return_attribute
attribute_error:
    push ax
    call set_errno
return_attribute:
    pop bp
    retf

; Validate the handle and clear its runtime flags before closing it.
close_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov dx, [bp + 0x6]
    cmp dx, [handle_count]
    jc short valid_handle
    mov ax, 0x6
    push ax
    call set_errno
    jmp short return_close
valid_handle:
    db 0x8b, 0xda ; mov bx, dx
    shl bx, 1
    mov word [bx + handle_flags], 0x0
    push dx
    nop
    push cs
    call dos_close
    pop cx
return_close:
    pop bp
    retf
dos_close:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ah, 0x3e
    mov bx, [bp + 0x6]
    int byte 0x21
    jc short close_error
    shl bx, 1
    mov word [bx + handle_flags], 0x0
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_dos_close
close_error:
    push ax
    call set_errno
return_dos_close:
    pop bp
    retf
