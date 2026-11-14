bits 16
org 0x2810

%define set_errno 0x700
%define format_temporary_path 0x827
%define unlink_file 0xdcb
%define release_memory 0x1b79
%define close_handle 0x27ca
%define write_handle 0x3e43
%define handle_count 0x1258
%define stream_table 0x10c8
%define handle_flags 0x125a

; Inspect the EOF flag or compare the current offset with the file end.
end_of_file:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    mov ax, [bp + 0x6]
    cmp ax, [handle_count]
    jc short check_handle_flags
    mov ax, 0x6
    push ax
    jmp short seek_error
check_handle_flags:
    mov bx, [bp + 0x6]
    shl bx, 1
    test word [bx + handle_flags], 0x200
    jz short query_device
at_eof:
    mov ax, 0x1
    jmp short return_eof
query_device:
    mov ax, 0x4400
    mov bx, [bp + 0x6]
    int byte 0x21
    jc short dos_seek_error
    test dl, 0x80
    jnz short before_eof
    mov ax, 0x4201
    db 0x33, 0xc9 ; xor cx, cx
    db 0x8b, 0xd1 ; mov dx, cx
    int byte 0x21
    jc short dos_seek_error
    push dx
    push ax
    mov ax, 0x4202
    db 0x33, 0xc9 ; xor cx, cx
    db 0x8b, 0xd1 ; mov dx, cx
    int byte 0x21
    mov [bp - 0x4], ax
    mov [bp - 0x2], dx
    pop dx
    pop cx
    jc short dos_seek_error
    mov ax, 0x4200
    int byte 0x21
    jc short dos_seek_error
    cmp dx, [bp - 0x2]
    jc short before_eof
    ja short eof_branch
    cmp ax, [bp - 0x4]
    jc short before_eof
eof_branch:
    jmp short at_eof
before_eof:
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_eof
dos_seek_error:
    push ax
seek_error:
    call set_errno
return_eof:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

; Flush output, release owned buffers, close the handle, and remove a temporary file.
close_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, 0xffff
    mov ax, [bp + 0x6]
    or ax, [bp + 0x8]
    jnz short check_stream_pointer
    jmp near return_stream_status
check_stream_pointer:
    les bx, word [bp + 0x6]
    mov ax, [es:bx + 0x12]
    cmp ax, [bp + 0x6]
    jz short check_buffer
    jmp near return_stream_status
check_buffer:
    les bx, word [bp + 0x6]
    cmp word [es:bx + 0x6], 0x0
    jz short close_stream_handle
    cmp word [es:bx], 0x0
    jnl short release_owned_buffer
    push word [bp + 0x8]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short return_stream_status
release_owned_buffer:
    les bx, word [bp + 0x6]
    test word [es:bx + 0x2], 0x4
    jz short close_stream_handle
    push word [es:bx + 0xa]
    push word [es:bx + 0x8]
    nop
    push cs
    call release_memory
    pop cx
    pop cx
close_stream_handle:
    les bx, word [bp + 0x6]
    cmp byte [es:bx + 0x4], 0x0
    jl short clear_stream
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call close_handle
    pop cx
    db 0x8b, 0xf0 ; mov si, ax
clear_stream:
    les bx, word [bp + 0x6]
    mov word [es:bx + 0x2], 0x0
    mov word [es:bx + 0x6], 0x0
    mov word [es:bx], 0x0
    mov byte [es:bx + 0x4], 0xff
    cmp word [es:bx + 0x10], 0x0
    jz short return_stream_status
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push ax
    push dx
    push word [es:bx + 0x10]
    call format_temporary_path
    push dx
    push ax
    nop
    push cs
    call unlink_file
    pop cx
    pop cx
    les bx, word [bp + 0x6]
    mov word [es:bx + 0x10], 0x0
return_stream_status:
    db 0x8b, 0xc6 ; mov ax, si
    pop si
    pop bp
    retf

; Flush a single stream or all streams when the argument is null.
flush_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov ax, [bp + 0x6]
    or ax, [bp + 0x8]
    jnz short check_flush_pointer
    nop
    push cs
    call flush_all_streams
    jmp near flush_success
check_flush_pointer:
    les bx, word [bp + 0x6]
    mov ax, [es:bx + 0x12]
    cmp ax, [bp + 0x6]
    jz short check_buffer_count
flush_failure:
    mov ax, 0xffff
    jmp near return_flush
check_buffer_count:
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jl short write_pending_output
    test word [es:bx + 0x2], 0x8
    jnz short reset_input_count
    mov ax, [es:bx + 0xe]
    mov dx, [bp + 0x6]
    add dx, byte 0x5
    cmp ax, [bp + 0x8]
    jz short check_unbuffered_pointer
    jmp near flush_success
check_unbuffered_pointer:
    cmp [es:bx + 0xc], dx
    jnz short flush_success
reset_input_count:
    les bx, word [bp + 0x6]
    mov word [es:bx], 0x0
    mov ax, [es:bx + 0xe]
    mov dx, [bp + 0x6]
    add dx, byte 0x5
    cmp ax, [bp + 0x8]
    jnz short flush_success
    cmp [es:bx + 0xc], dx
    jnz short flush_success
    mov ax, [es:bx + 0xa]
    mov dx, [es:bx + 0x8]
    mov [es:bx + 0xe], ax
    mov [es:bx + 0xc], dx
    jmp short flush_success
    jmp short flush_success
write_pending_output:
    les bx, word [bp + 0x6]
    mov ax, [es:bx + 0x6]
    add ax, [es:bx]
    inc ax
    db 0x8b, 0xf0 ; mov si, ax
    sub [es:bx], si
    push ax
    mov ax, [es:bx + 0xa]
    mov dx, [es:bx + 0x8]
    mov [es:bx + 0xe], ax
    mov [es:bx + 0xc], dx
    push ax
    push dx
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_handle
    add sp, byte 0x8
    db 0x3b, 0xc6 ; cmp ax, si
    jz short flush_success
    les bx, word [bp + 0x6]
    test word [es:bx + 0x2], 0x200
    jnz short flush_success
    or word [es:bx + 0x2], 0x10
    jmp near flush_failure
flush_success:
    db 0x33, 0xc0 ; xor ax, ax
return_flush:
    pop si
    pop bp
    retf
flush_all_streams:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    push di
    db 0x33, 0xff ; xor di, di
    mov si, [handle_count]
    mov word [bp - 0x2], ds
    mov word [bp - 0x4], stream_table
    jmp short check_flush_count
test_open_stream:
    les bx, word [bp - 0x4]
    test word [es:bx + 0x2], 0x3
    jz short next_stream
    push word [bp - 0x2]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    inc di
next_stream:
    add word [bp - 0x4], 0x14
check_flush_count:
    db 0x8b, 0xc6 ; mov ax, si
    dec si
    db 0x0b, 0xc0 ; or ax, ax
    jnz short test_open_stream
    db 0x8b, 0xc7 ; mov ax, di
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
