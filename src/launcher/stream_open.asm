bits 16
org 0x2a4e

%define is_device 0x74b
%define close_stream 0x2887
%define open_dos_file 0x3247
%define set_buffer 0x3995
%define handle_count 0x1258
%define stream_table 0x10c8
%define default_open_mode 0x1282
%define close_all_hook 0x10c0
%define close_all_streams 0x3fd0

; Translate the stdio mode string to DOS open flags and stream permissions.
parse_stream_mode:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    db 0x33, 0xff ; xor di, di
    les bx, word [bp + 0xc]
    inc word [bp + 0xc]
    mov cl, [es:bx]
    db 0x8a, 0xc1 ; mov al, cl
    cmp al, 0x72
    jnz short check_write_mode
    mov dx, 0x1
    mov si, 0x1
    jmp short read_mode_modifier
check_write_mode:
    cmp cl, 0x77
    jnz short check_append_mode
    mov dx, 0x302
    jmp short write_permissions
check_append_mode:
    cmp cl, 0x61
    jnz short invalid_mode
    mov dx, 0x902
write_permissions:
    mov di, 0x80
    mov si, 0x2
    jmp short read_mode_modifier
invalid_mode:
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_mode
read_mode_modifier:
    les bx, word [bp + 0xc]
    mov cl, [es:bx]
    inc word [bp + 0xc]
    cmp cl, 0x2b
    jz short update_mode
    les bx, word [bp + 0xc]
    cmp byte [es:bx], 0x2b
    jnz short check_text_mode
    cmp cl, 0x74
    jz short update_mode
    cmp cl, 0x62
    jnz short check_text_mode
update_mode:
    cmp cl, 0x2b
    jnz short read_write_flags
    les bx, word [bp + 0xc]
    mov cl, [es:bx]
read_write_flags:
    and dx, byte -4
    or dx, byte 0x4
    mov di, 0x180
    mov si, 0x3
check_text_mode:
    cmp cl, 0x74
    jnz short check_binary_mode
    or dx, strict word 0x4000
    jmp short install_cleanup
check_binary_mode:
    cmp cl, 0x62
    jnz short use_default_mode
    or dx, strict word 0x8000
    jmp short binary_stream
use_default_mode:
    mov ax, [default_open_mode]
    and ax, 0xc000
    db 0x0b, 0xd0 ; or dx, ax
    db 0x8b, 0xc2 ; mov ax, dx
    test ax, 0x8000
    jz short install_cleanup
binary_stream:
    or si, byte 0x40
install_cleanup:
    mov word [close_all_hook + 2], 0x0
    mov word [close_all_hook], close_all_streams
    les bx, word [bp + 0x8]
    mov [es:bx], dx
    les bx, word [bp + 0x4]
    mov [es:bx], di
    db 0x8b, 0xc6 ; mov ax, si
return_mode:
    pop di
    pop si
    pop bp
    ret word 0xc

; Initialize a stream and install its buffer.
open_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push word [bp + 0x8]
    push word [bp + 0x6]
    push ss
    lea ax, [bp - 0x2]
    push ax
    push ss
    lea ax, [bp - 0x4]
    push ax
    call parse_stream_mode
    les bx, word [bp + 0xe]
    mov [es:bx + 0x2], ax
    db 0x0b, 0xc0 ; or ax, ax
    jz short reset_failed_stream
    cmp byte [es:bx + 0x4], 0x0
    jnl short check_stream_device
    push word [bp - 0x4]
    mov ax, [bp - 0x2]
    or ax, [bp + 0x4]
    push ax
    push word [bp + 0xc]
    push word [bp + 0xa]
    nop
    push cs
    call open_dos_file
    add sp, byte 0x8
    les bx, word [bp + 0xe]
    mov [es:bx + 0x4], al
    db 0x0a, 0xc0 ; or al, al
    jnl short check_stream_device
reset_failed_stream:
    les bx, word [bp + 0xe]
    mov byte [es:bx + 0x4], 0xff
    mov word [es:bx + 0x2], 0x0
return_null_stream:
    db 0x33, 0xd2 ; xor dx, dx
    db 0x33, 0xc0 ; xor ax, ax
    jmp short restore_open_frame
check_stream_device:
    les bx, word [bp + 0xe]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call is_device
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jz short configure_stream_buffer
    les bx, word [bp + 0xe]
    or word [es:bx + 0x2], 0x200
configure_stream_buffer:
    mov ax, 0x200
    push ax
    les bx, word [bp + 0xe]
    test word [es:bx + 0x2], 0x200
    jz short full_buffering
    mov ax, 0x1
    jmp short set_stream_buffer_flags
full_buffering:
    db 0x33, 0xc0 ; xor ax, ax
set_stream_buffer_flags:
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push word [bp + 0x10]
    push word [bp + 0xe]
    nop
    push cs
    call set_buffer
    add sp, byte 0xc
    db 0x0b, 0xc0 ; or ax, ax
    jz short return_open_stream
    push word [bp + 0x10]
    push word [bp + 0xe]
    nop
    push cs
    call close_stream
    pop cx
    pop cx
    jmp short return_null_stream
return_open_stream:
    les bx, word [bp + 0xe]
    mov word [es:bx + 0x10], 0x0
    mov dx, [bp + 0x10]
    mov ax, [bp + 0xe]
restore_open_frame:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xe

; Find a slot whose DOS handle is negative.
find_free_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    mov word [bp - 0x2], ds
    mov word [bp - 0x4], stream_table
inspect_stream_slot:
    les bx, word [bp - 0x4]
    cmp byte [es:bx + 0x4], 0x0
    jl short check_free_stream
    mov ax, [bp - 0x4]
    add word [bp - 0x4], 0x14
    push ax
    mov ax, [handle_count]
    mov dx, 0x14
    imul dx
    add ax, stream_table
    pop dx
    db 0x3b, 0xd0 ; cmp dx, ax
    jc short inspect_stream_slot
check_free_stream:
    les bx, word [bp - 0x4]
    cmp byte [es:bx + 0x4], 0x0
    jl short return_free_stream
    db 0x33, 0xd2 ; xor dx, dx
    db 0x33, 0xc0 ; xor ax, ax
    jmp short restore_find_frame
return_free_stream:
    mov dx, [bp - 0x2]
    mov ax, [bp - 0x4]
restore_find_frame:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret
fopen:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    call find_free_stream
    mov [bp - 0x2], dx
    mov [bp - 0x4], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short open_available_stream
    db 0x33, 0xd2 ; xor dx, dx
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_fopen
open_available_stream:
    push word [bp - 0x2]
    push word [bp - 0x4]
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp + 0xc]
    push word [bp + 0xa]
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call open_stream
return_fopen:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
