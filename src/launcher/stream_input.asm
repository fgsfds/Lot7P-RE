bits 16
org 0x2fbe

%define end_of_file 0x2810
%define flush_stream 0x293f
%define read_with_translation 0x38c4
%define stream_table 0x10c8
%define unbuffered_byte 0x1510

; Flush line-buffered output before reading from a device.
flush_line_buffered_outputs:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    mov si, 0x14
    mov word [bp - 0x2], ds
    mov word [bp - 0x4], stream_table
    jmp short check_stream_count
check_line_buffer:
    les bx, word [bp - 0x4]
    mov ax, [es:bx + 0x2]
    and ax, strict word 0x300
    cmp ax, strict word 0x300
    jnz short next_stream
    push word [bp - 0x2]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
next_stream:
    add word [bp - 0x4], 0x14
check_stream_count:
    db 0x8b, 0xc6 ; mov ax, si
    dec si
    db 0x0b, 0xc0 ; or ax, ax
    jnz short check_line_buffer
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret

; Refill the stream buffer and update its EOF and error flags.
refill_input_buffer:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    les bx, word [bp + 0x4]
    test word [es:bx + 0x2], 0x200
    jz short read_buffer
    call flush_line_buffered_outputs
read_buffer:
    les bx, word [bp + 0x4]
    push word [es:bx + 0x6]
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
    call read_with_translation
    add sp, byte 0x8
    les bx, word [bp + 0x4]
    mov [es:bx], ax
    db 0x0b, 0xc0 ; or ax, ax
    jng short check_read_result
    and word [es:bx + 0x2], -33
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_refill
check_read_result:
    les bx, word [bp + 0x4]
    cmp word [es:bx], 0x0
    jnz short mark_buffer_error
    mov ax, [es:bx + 0x2]
    and ax, strict word 0xfe7f
    or ax, strict word 0x20
    mov [es:bx + 0x2], ax
    jmp short buffer_eof
mark_buffer_error:
    les bx, word [bp + 0x4]
    mov word [es:bx], 0x0
    or word [es:bx + 0x2], 0x10
buffer_eof:
    mov ax, 0xffff
return_refill:
    pop bp
    ret word 0x4
refill_and_read:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    les bx, word [bp + 0x6]
    inc word [es:bx]
    push word [bp + 0x8]
    push bx
    push cs
    call getc
    pop cx
    pop cx
    pop bp
    retf

; Provide a near entry into the far character reader.
near_getc:
    pop ax
    push cs
    push ax
getc:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov ax, [bp + 0x6]
    or ax, [bp + 0x8]
    jnz short check_buffered_input
return_failure:
    mov ax, 0xffff
    jmp near restore_getc_frame
check_buffered_input:
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jng short check_input_state
read_buffered_byte:
    les bx, word [bp + 0x6]
    dec word [es:bx]
    mov ax, [es:bx + 0xe]
    mov si, [es:bx + 0xc]
    inc word [es:bx + 0xc]
    mov es, ax
    mov al, [es:si]
    jmp near return_byte
check_input_state:
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jl short mark_stream_error
    test word [es:bx + 0x2], 0x110
    jnz short mark_stream_error
    test word [es:bx + 0x2], 0x1
    jz short mark_stream_error
    les bx, word [bp + 0x6]
    or word [es:bx + 0x2], strict word 0x80
    cmp word [es:bx + 0x6], 0x0
    jz short unbuffered_read
    push word [bp + 0x8]
    push bx
    call refill_input_buffer
    db 0x0b, 0xc0 ; or ax, ax
    jz short read_buffered_byte
    jmp short return_failure
resume_buffered_byte:
    jmp short read_buffered_byte
unbuffered_read:
    les bx, word [bp + 0x6]
    test word [es:bx + 0x2], 0x200
    jz short read_one_byte
    call flush_line_buffered_outputs
read_one_byte:
    mov ax, 0x1
    push ax
    push ds
    mov ax, unbuffered_byte
    push ax
    les bx, word [bp + 0x6]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call read_with_translation
    add sp, byte 0x8
    db 0x0b, 0xc0 ; or ax, ax
    jnz short check_carriage_return
    les bx, word [bp + 0x6]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call end_of_file
    pop cx
    cmp ax, strict word 0x1
    jz short mark_stream_eof
mark_stream_error:
    les bx, word [bp + 0x6]
    or word [es:bx + 0x2], 0x10
    jmp near return_failure
mark_stream_eof:
    les bx, word [bp + 0x6]
    mov ax, [es:bx + 0x2]
    and ax, strict word 0xfe7f
    or ax, strict word 0x20
    mov [es:bx + 0x2], ax
    jmp near return_failure
check_carriage_return:
    cmp byte [unbuffered_byte], 0xd
    jnz short clear_stream_eof
    les bx, word [bp + 0x6]
    test word [es:bx + 0x2], 0x40
    jz short unbuffered_read
clear_stream_eof:
    les bx, word [bp + 0x6]
    and word [es:bx + 0x2], -33
    mov al, [unbuffered_byte]
return_byte:
    mov ah, 0x0
restore_getc_frame:
    pop si
    pop bp
    retf
getchar:
    push ds
    mov ax, stream_table
    push ax
    push cs
    call getc
    pop cx
    pop cx
    retf
