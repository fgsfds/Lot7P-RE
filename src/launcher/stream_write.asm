bits 16
org 0x3e43

%define set_errno 0x700
%define seek_handle 0x7fe
%define close_stream 0x2887
%define flush_stream 0x293f
%define handle_count 0x1258
%define handle_flags 0x125a
%define stream_table 0x10c8

; Write binary data directly or expand LF to CRLF for text handles.
write_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x8e
    push si
    push di
    mov di, [bp + 0x6]
    cmp di, [handle_count]
    jc short check_count
    mov ax, 0x6
    push ax
    call set_errno
    jmp near restore_writer
check_count:
    mov ax, [bp + 0xc]
    inc ax
    cmp ax, strict word 0x2
    jnc short check_append
    db 0x33, 0xc0 ; xor ax, ax
    jmp near restore_writer
check_append:
    db 0x8b, 0xdf ; mov bx, di
    shl bx, 1
    test word [bx + handle_flags], 0x800
    jz short check_text_mode
    mov ax, 0x2
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push di
    nop
    push cs
    call seek_handle
    add sp, 0x8
check_text_mode:
    db 0x8b, 0xdf ; mov bx, di
    shl bx, 1
    test word [bx + handle_flags], 0x4000
    jnz short setup_text_write
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push di
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    jmp near restore_writer
setup_text_write:
    db 0x8b, 0xdf ; mov bx, di
    shl bx, 1
    and word [bx + handle_flags], 0xfdff
    mov ax, [bp + 0xa]
    mov dx, [bp + 0x8]
    mov [bp - 0xa], ax
    mov [bp - 0xc], dx
    mov ax, [bp + 0xc]
    mov [bp - 0x6], ax
    jmp short reset_buffer
take_byte:
    dec word [bp - 0x6]
    les bx, word [bp - 0xc]
    inc word [bp - 0xc]
    mov al, [es:bx]
    mov [bp - 0x7], al
    cmp al, 0xa
    jnz short store_byte
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0xd
    inc word [bp - 0x4]
store_byte:
    les bx, word [bp - 0x4]
    mov al, [bp - 0x7]
    mov [es:bx], al
    inc word [bp - 0x4]
    lea ax, [bp - 0x8e]
    mov dx, [bp - 0x4]
    db 0x33, 0xdb ; xor bx, bx
    db 0x2b, 0xd0 ; sub dx, ax
    sbb bx, 0x0
    db 0x0b, 0xdb ; or bx, bx
    jl short test_remaining
    jnz short flush_text_buffer
    cmp dx, 0x80
    jc short test_remaining
flush_text_buffer:
    lea ax, [bp - 0x8e]
    mov si, [bp - 0x4]
    db 0x33, 0xd2 ; xor dx, dx
    db 0x2b, 0xf0 ; sub si, ax
    sbb dx, 0x0
    push si
    push ss
    push ax
    push di
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    db 0x8b, 0xd0 ; mov dx, ax
    db 0x3b, 0xc6 ; cmp ax, si
    jz short reset_buffer
    cmp dx, -1
    jnz short partial_buffer_write
return_error:
    mov ax, 0xffff
    jmp short finish_short_write
partial_buffer_write:
    mov ax, [bp + 0xc]
    sub ax, [bp - 0x6]
    jmp short partial_tail_write
reset_buffer:
    lea ax, [bp - 0x8e]
    mov word [bp - 0x2], ss
    mov [bp - 0x4], ax
test_remaining:
    cmp word [bp - 0x6], 0x0
    jz short flush_tail
    jmp near take_byte
flush_tail:
    lea ax, [bp - 0x8e]
    mov si, [bp - 0x4]
    db 0x33, 0xd2 ; xor dx, dx
    db 0x2b, 0xf0 ; sub si, ax
    sbb dx, 0x0
    db 0x8b, 0xc6 ; mov ax, si
    db 0x0b, 0xc0 ; or ax, ax
    jna short return_input_count
    push si
    push ss
    lea ax, [bp - 0x8e]
    push ax
    push di
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    db 0x8b, 0xd0 ; mov dx, ax
    db 0x3b, 0xc6 ; cmp ax, si
    jz short return_input_count
    cmp dx, -1
    jz short return_error
    mov ax, [bp + 0xc]
partial_tail_write:
    db 0x03, 0xc2 ; add ax, dx
    db 0x2b, 0xc6 ; sub ax, si
finish_short_write:
    jmp short restore_writer
return_input_count:
    mov ax, [bp + 0xc]
restore_writer:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

; Call DOS write and update the runtime handle flags on success.
write_raw_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov bx, [bp + 0x6]
    shl bx, 1
    test word [bx + handle_flags], 0x1
    jz short write_dos
    mov ax, 0x5
    push ax
    jmp short report_error
write_dos:
    push ds
    mov ah, 0x40
    mov bx, [bp + 0x6]
    mov cx, [bp + 0xc]
    lds dx, word [bp + 0x8]
    int byte 0x21
    pop ds
    jc short push_dos_error
    push ax
    mov bx, [bp + 0x6]
    shl bx, 1
    or word [bx + handle_flags], 0x1000
    pop ax
    jmp short return_raw_write
push_dos_error:
    push ax
report_error:
    call set_errno
return_raw_write:
    pop bp
    retf

; Close each active stream before runtime termination.
close_all_streams:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x4
    push si
    db 0x33, 0xf6 ; xor si, si
    mov word [bp - 0x2], ds
    mov word [bp - 0x4], stream_table
    cmp si, [handle_count]
    jnc short return_close_all
test_stream:
    les bx, word [bp - 0x4]
    test word [es:bx + 0x2], 0x3
    jz short next_stream
    push word [bp - 0x2]
    push bx
    nop
    push cs
    call close_stream
    pop cx
    pop cx
next_stream:
    add word [bp - 0x4], 0x14
    inc si
    cmp si, [handle_count]
    jc short test_stream
return_close_all:
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

; Flush the four standard stream entries visited by the runtime.
flush_standard_streams:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x4
    push si
    mov si, 0x4
    mov word [bp - 0x2], ds
    mov word [bp - 0x4], stream_table
    jmp short test_standard_count
test_standard_stream:
    les bx, word [bp - 0x4]
    test word [es:bx + 0x2], 0x3
    jz short next_standard_stream
    push word [bp - 0x2]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
next_standard_stream:
    dec si
    add word [bp - 0x4], 0x14
test_standard_count:
    db 0x0b, 0xf6 ; or si, si
    jnz short test_standard_stream
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
