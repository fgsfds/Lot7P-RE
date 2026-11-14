bits 16
org 0x3405

%define seek_handle 0x7fe
%define format_output 0xdfb
%define flush_stream 0x293f
%define copy_far_memory 0x31f6
%define write_handle 0x3e43
%define write_raw_handle 0x3f94
%define stdout_stream 0x10dc
%define pending_character 0x1512
%define carriage_return 0x13ba
%define handle_flags 0x125a

; Format to stdout through the stream-output callback.
printf:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ax, write_formatted_chunk
    push ax
    push ds
    mov ax, stdout_stream
    push ax
    push word [bp + 0x8]
    push word [bp + 0x6]
    lea ax, [bp + 0xa]
    push ax
    call format_output
    pop bp
    retf
putc_slow:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    les bx, word [bp + 0x8]
    dec word [es:bx]
    push word [bp + 0xa]
    push bx
    mov al, [bp + 0x6]
    cbw
    push ax
    nop
    push cs
    call putc_impl
    add sp, 0x6
    pop bp
    retf

; Write a character, flushing on a line break when line buffered.
putc_impl:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov al, [bp + 0x6]
    mov [pending_character], al
    les bx, word [bp + 0x8]
    cmp word [es:bx], -1
    jnl short validate_output_mode
    inc word [es:bx]
    mov ax, [es:bx + 0xe]
    mov si, [es:bx + 0xc]
    inc word [es:bx + 0xc]
    mov dl, [pending_character]
    mov es, ax
    mov [es:si], dl
    mov es, word [bp + 0xa]
    test word [es:bx + 0x2], 0x8
    jnz short check_line_break
    jmp near return_character
check_line_break:
    cmp byte [pending_character], 0xa
    jz short flush_line
    cmp byte [pending_character], 0xd
    jz short flush_line
    jmp near return_character
flush_line:
    push word [bp + 0xa]
    push word [bp + 0x8]
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short putc_failed
    jmp near return_character
putc_failed:
    mov ax, 0xffff
    jmp near restore_putc_frame
    jmp near return_character
validate_output_mode:
    les bx, word [bp + 0x8]
    test word [es:bx + 0x2], 0x90
    jnz short mark_output_error
    test word [es:bx + 0x2], 0x2
    jnz short mark_writing
mark_output_error:
    les bx, word [bp + 0x8]
    or word [es:bx + 0x2], 0x10
    jmp short putc_failed
mark_writing:
    les bx, word [bp + 0x8]
    or word [es:bx + 0x2], strict word 0x100
    cmp word [es:bx + 0x6], 0x0
    jz short check_append_character
    cmp word [es:bx], 0x0
    jz short begin_output_buffer
    push word [bp + 0xa]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short putc_failed
begin_output_buffer:
    les bx, word [bp + 0x8]
    mov ax, [es:bx + 0x6]
    neg ax
    mov [es:bx], ax
    mov ax, [es:bx + 0xe]
    mov si, [es:bx + 0xc]
    inc word [es:bx + 0xc]
    mov dl, [pending_character]
    mov es, ax
    mov [es:si], dl
    mov es, word [bp + 0xa]
    test word [es:bx + 0x2], 0x8
    jnz short check_first_line_break
    jmp near return_character
check_first_line_break:
    cmp byte [pending_character], 0xa
    jz short flush_first_line
    cmp byte [pending_character], 0xd
    jz short flush_first_line
    jmp near return_character
flush_first_line:
    push word [bp + 0xa]
    push word [bp + 0x8]
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short report_flush_failure
    jmp near return_character
report_flush_failure:
    jmp near putc_failed
    jmp near return_character
check_append_character:
    les bx, word [bp + 0x8]
    mov al, [es:bx + 0x4]
    cbw
    shl ax, 1
    db 0x8b, 0xd8 ; mov bx, ax
    test word [bx + handle_flags], 0x800
    jz short check_text_character
    mov ax, 0x2
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    mov bx, [bp + 0x8]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, 0x8
check_text_character:
    cmp byte [pending_character], 0xa
    jnz short write_character
    les bx, word [bp + 0x8]
    test word [es:bx + 0x2], 0x40
    jnz short write_character
    mov ax, 0x1
    push ax
    push ds
    mov ax, carriage_return
    push ax
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    cmp ax, strict word 0x1
    jnz short handle_short_character
write_character:
    mov ax, 0x1
    push ax
    push ds
    mov ax, pending_character
    push ax
    les bx, word [bp + 0x8]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    cmp ax, strict word 0x1
    jz short return_character
handle_short_character:
    les bx, word [bp + 0x8]
    test word [es:bx + 0x2], 0x200
    jnz short return_character
    jmp near mark_output_error
return_character:
    mov al, [pending_character]
    mov ah, 0x0
restore_putc_frame:
    pop si
    pop bp
    retf
putchar:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ds
    mov ax, stdout_stream
    push ax
    push word [bp + 0x6]
    push cs
    call putc_impl
    add sp, 0x6
    pop bp
    retf

; Write one chunk from the formatter, using the stream mode and buffer capacity.
write_formatted_chunk:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2
    push si
    push di
    mov di, [bp + 0x8]
    mov [bp - 0x2], di
    les bx, word [bp + 0x4]
    test word [es:bx + 0x2], 0x8
    jz short check_binary_stream
    jmp short check_line_buffer_count
write_line_buffered_character:
    push word [bp + 0x6]
    push word [bp + 0x4]
    les bx, word [bp + 0xa]
    inc word [bp + 0xa]
    mov al, [es:bx]
    cbw
    push ax
    push cs
    call putc_impl
    add sp, 0x6
    cmp ax, strict word 0xffff
    jnz short check_line_buffer_count
chunk_failed:
    db 0x33, 0xc0 ; xor ax, ax
    jmp near restore_chunk_frame
check_line_buffer_count:
    db 0x8b, 0xc7 ; mov ax, di
    dec di
    db 0x0b, 0xc0 ; or ax, ax
    jnz short write_line_buffered_character
    jmp near return_chunk_length
check_binary_stream:
    les bx, word [bp + 0x4]
    test word [es:bx + 0x2], 0x40
    jnz short check_binary_buffer
    jmp near write_text_chunk
check_binary_buffer:
    cmp word [es:bx + 0x6], 0x0
    jnz short compare_buffer_capacity
    jmp near write_unbuffered_binary
compare_buffer_capacity:
    cmp [es:bx + 0x6], di
    jnc short buffer_binary_chunk
    cmp word [es:bx], 0x0
    jz short check_binary_append
    push word [bp + 0x6]
    push bx
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short chunk_failed
check_binary_append:
    les bx, word [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    shl ax, 1
    db 0x8b, 0xd8 ; mov bx, ax
    test word [bx + handle_flags], 0x800
    jz short write_large_binary_chunk
    mov ax, 0x2
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    mov bx, [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, 0x8
write_large_binary_chunk:
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    les bx, word [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    db 0x3b, 0xc7 ; cmp ax, di
    jnz short report_large_chunk_failure
    jmp near return_chunk_length
report_large_chunk_failure:
    jmp near chunk_failed
    jmp near return_chunk_length
buffer_binary_chunk:
    les bx, word [bp + 0x4]
    mov ax, [es:bx]
    db 0x03, 0xc7 ; add ax, di
    jl short copy_binary_chunk
    cmp word [es:bx], 0x0
    jnz short flush_binary_buffer
    mov ax, 0xffff
    sub ax, [es:bx + 0x6]
    mov [es:bx], ax
    jmp short copy_binary_chunk
flush_binary_buffer:
    push word [bp + 0x6]
    push word [bp + 0x4]
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jz short copy_binary_chunk
    jmp near chunk_failed
copy_binary_chunk:
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    les bx, word [bp + 0x4]
    push word [es:bx + 0xe]
    push word [es:bx + 0xc]
    nop
    push cs
    call copy_far_memory
    add sp, 0xa
    les bx, word [bp + 0x4]
    mov ax, [es:bx]
    db 0x03, 0xc7 ; add ax, di
    mov [es:bx], ax
    add [es:bx + 0xc], di
    jmp near return_chunk_length
write_unbuffered_binary:
    les bx, word [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    shl ax, 1
    db 0x8b, 0xd8 ; mov bx, ax
    test word [bx + handle_flags], 0x800
    jz short write_binary_chunk
    mov ax, 0x2
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    mov bx, [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, 0x8
write_binary_chunk:
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    les bx, word [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_raw_handle
    add sp, 0x8
    db 0x3b, 0xc7 ; cmp ax, di
    jnz short report_binary_failure
    jmp near return_chunk_length
report_binary_failure:
    jmp near chunk_failed
    jmp short return_chunk_length
write_text_chunk:
    les bx, word [bp + 0x4]
    cmp word [es:bx + 0x6], 0x0
    jz short write_unbuffered_text
    jmp short check_text_count
append_text_character:
    les bx, word [bp + 0x4]
    inc word [es:bx]
    jnl short write_text_character
    mov ax, [es:bx + 0xe]
    mov si, [es:bx + 0xc]
    inc word [es:bx + 0xc]
    les bx, word [bp + 0xa]
    inc word [bp + 0xa]
    mov dl, [es:bx]
    mov es, ax
    mov [es:si], dl
    db 0x8a, 0xc2 ; mov al, dl
    mov ah, 0x0
    jmp short check_text_result
write_text_character:
    push word [bp + 0x6]
    push word [bp + 0x4]
    les bx, word [bp + 0xa]
    inc word [bp + 0xa]
    mov al, [es:bx]
    push ax
    push cs
    call putc_slow
    add sp, 0x6
check_text_result:
    cmp ax, strict word 0xffff
    jnz short check_text_count
    jmp near chunk_failed
check_text_count:
    db 0x8b, 0xc7 ; mov ax, di
    dec di
    db 0x0b, 0xc0 ; or ax, ax
    jnz short append_text_character
    jmp short return_chunk_length
write_unbuffered_text:
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    les bx, word [bp + 0x4]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call write_handle
    add sp, 0x8
    db 0x3b, 0xc7 ; cmp ax, di
    jz short return_chunk_length
    jmp near chunk_failed
return_chunk_length:
    mov ax, [bp - 0x2]
restore_chunk_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xa
