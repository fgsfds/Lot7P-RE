bits 16
org 0x2ddc

%define seek_handle 0x7fe
%define flush_stream 0x293f
%define handle_flags 0x125a

; Count the DOS bytes represented by the active part of a stream buffer.
count_buffer_offsets:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    les bx, word [bp + 0x4]
    cmp word [es:bx], 0x0
    jnl short count_input_bytes
    mov cx, [es:bx + 0x6]
    add cx, [es:bx]
    inc cx
    db 0x8b, 0xf1 ; mov si, cx
    jmp short check_text_translation
count_input_bytes:
    les bx, word [bp + 0x4]
    mov ax, [es:bx]
    cwd
    db 0x33, 0xc2 ; xor ax, dx
    db 0x2b, 0xc2 ; sub ax, dx
    db 0x8b, 0xc8 ; mov cx, ax
    db 0x8b, 0xf0 ; mov si, ax
check_text_translation:
    les bx, word [bp + 0x4]
    test word [es:bx + 0x2], 0x40
    jnz short return_buffer_offset
    les bx, word [bp + 0x4]
    mov ax, [es:bx + 0xe]
    mov dx, [es:bx + 0xc]
    mov [bp - 0x2], ax
    mov [bp - 0x4], dx
    cmp word [es:bx], 0x0
    jnl short check_input_count
    jmp short check_output_count
scan_previous_output_byte:
    dec word [bp - 0x4]
    les bx, word [bp - 0x4]
    cmp byte [es:bx], 0xa
    jnz short check_output_count
    inc si
check_output_count:
    db 0x8b, 0xc1 ; mov ax, cx
    dec cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short scan_previous_output_byte
    jmp short return_buffer_offset
scan_next_input_byte:
    les bx, word [bp - 0x4]
    inc word [bp - 0x4]
    cmp byte [es:bx], 0xa
    jnz short check_input_count
    inc si
check_input_count:
    db 0x8b, 0xc1 ; mov ax, cx
    dec cx
    db 0x0b, 0xc0 ; or ax, ax
    jnz short scan_next_input_byte
return_buffer_offset:
    db 0x8b, 0xc6 ; mov ax, si
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0x4

; Flush and reset a stream before seeking. Relative seeks account for unread data.
seek_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 0xe]
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call flush_stream
    pop cx
    pop cx
    db 0x0b, 0xc0 ; or ax, ax
    jz short adjust_relative_seek
    mov ax, 0xffff
    jmp short return_seek
adjust_relative_seek:
    cmp si, byte 0x1
    jnz short reset_stream_buffer
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jng short reset_stream_buffer
    push word [bp + 0x8]
    push bx
    call count_buffer_offsets
    cwd
    sub [bp + 0xa], ax
    sbb [bp + 0xc], dx
reset_stream_buffer:
    les bx, word [bp + 0x6]
    and word [es:bx + 0x2], strict word 0xfe5f
    mov word [es:bx], 0x0
    mov ax, [es:bx + 0xa]
    mov dx, [es:bx + 0x8]
    mov [es:bx + 0xe], ax
    mov [es:bx + 0xc], dx
    push si
    push word [bp + 0xc]
    push word [bp + 0xa]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, byte 0x8
    cmp dx, byte -1
    jnz short seek_success
    cmp ax, strict word 0xffff
    jnz short seek_success
    mov ax, 0xffff
    jmp short return_seek
seek_success:
    db 0x33, 0xc0 ; xor ax, ax
return_seek:
    pop si
    pop bp
    retf

; Compute the logical position from the DOS handle offset and buffered bytes.
tell_stream:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x8
    mov ax, 0x1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    les bx, word [bp + 0x6]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, byte 0x8
    mov [bp - 0x2], dx
    mov [bp - 0x4], ax
    cmp dx, byte -1
    jnz short check_pending_output
    cmp ax, strict word 0xffff
    jnz short check_pending_output
    jmp near return_position
check_pending_output:
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jl short check_append_mode
    jmp near subtract_unread_input
check_append_mode:
    mov al, [es:bx + 0x4]
    cbw
    shl ax, 1
    db 0x8b, 0xd8 ; mov bx, ax
    test word [bx + handle_flags], 0x800
    jz short add_pending_output
    mov ax, 0x2
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    mov bx, [bp + 0x6]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, byte 0x8
    mov [bp - 0x6], dx
    mov [bp - 0x8], ax
    cmp dx, byte -1
    jnz short restore_dos_position
    cmp ax, strict word 0xffff
    jz short restore_tell_frame
restore_dos_position:
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    push word [bp - 0x2]
    push word [bp - 0x4]
    les bx, word [bp + 0x6]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call seek_handle
    add sp, byte 0x8
    cmp dx, byte -1
    jnz short use_end_offset
    cmp ax, strict word 0xffff
    jnz short use_end_offset
    mov dx, 0xffff
    mov ax, 0xffff
    jmp short restore_tell_frame
use_end_offset:
    mov ax, [bp - 0x6]
    mov dx, [bp - 0x8]
    mov [bp - 0x2], ax
    mov [bp - 0x4], dx
add_pending_output:
    push word [bp + 0x8]
    push word [bp + 0x6]
    call count_buffer_offsets
    cwd
    add [bp - 0x4], ax
    adc [bp - 0x2], dx
    jmp short return_position
subtract_unread_input:
    push word [bp + 0x8]
    push word [bp + 0x6]
    call count_buffer_offsets
    cwd
    sub [bp - 0x4], ax
    sbb [bp - 0x2], dx
return_position:
    mov dx, [bp - 0x2]
    mov ax, [bp - 0x4]
restore_tell_frame:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
