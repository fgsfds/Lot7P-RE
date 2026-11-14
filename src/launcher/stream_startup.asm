bits 16
org 0xd11

%define stream_table 0x10c8
%define stream_size 20
%define handle_count 0x1258
%define handle_flags 0x125a
%define is_device 0x74b
%define set_buffer 0x3995
%define set_errno 0x700

%macro stream_offset 0
    db 0x8b, 0xc1 ; mov ax, cx
    mov dx, stream_size
    imul dx
%endmacro

%macro initialize_buffer 2
    mov al, [%1 + 4]
    cbw
    push ax
    nop
    push cs
    call is_device
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short %%device
    and word [%1 + 2], 0xfdff
%%device:
    mov ax, 0x200
    push ax
    test word [%1 + 2], 0x200
    jz short %%full_buffer
    mov ax, %2
    jmp short %%set_buffer
%%full_buffer:
    db 0x33, 0xc0 ; xor ax, ax
%%set_buffer:
    push ax
    db 0x33, 0xc0, 0x33, 0xd2 ; clear DX:AX
    push ax
    push dx
    push ds
    mov ax, %1
    push ax
    nop
    push cs
    call set_buffer
    add sp, byte 12
%endmacro

initialize_streams:
    mov cx, 5
    cmp cx, [handle_count]
    jae short .standard_streams
.next_stream:
    db 0x8b, 0xd9 ; mov bx, cx
    shl bx, 1
    mov word [bx + handle_flags], 0
    stream_offset
    db 0x8b, 0xd8 ; mov bx, ax
    mov byte [bx + stream_table + 4], -1
    stream_offset
    add ax, stream_table
    push ax
    stream_offset
    db 0x8b, 0xd8 ; mov bx, ax
    pop ax
    mov [bx + stream_table + 18], ax
    inc cx
    cmp cx, [handle_count]
    jb short .next_stream
.standard_streams:
    initialize_buffer stream_table, 1
    initialize_buffer stream_table + stream_size, 2
    ret

unlink_file:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ds
    mov ah, 0x41
    lds dx, [bp + 6]
    int 0x21
    pop ds
    jc short .failed
    db 0x33, 0xc0 ; xor ax, ax
    jmp short .done
.failed:
    push ax
    call set_errno
.done:
    pop bp
    retf

; Emit four uppercase hexadecimal characters from DX to ES:DI.
write_hex_word:
    db 0x8a, 0xc6 ; mov al, dh
    call write_hex_byte
    db 0x8a, 0xc2 ; mov al, dl
write_hex_byte:
    aam 16
    db 0x86, 0xe0 ; xchg ah, al
    call write_hex_digit
    db 0x86, 0xe0 ; xchg ah, al
write_hex_digit:
    add al, 0x90
    daa
    adc al, 0x40
    daa
    stosb
    ret
