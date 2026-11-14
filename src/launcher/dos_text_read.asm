bits 16
org 0x38c4

%define set_errno 0x700
%define seek_handle 0x7fe
%define read_handle 0x915
%define handle_flags 0x125a
%define handle_count 0x1258

; Read through DOS and translate carriage returns and Ctrl-Z in text mode.
read_with_translation:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    push di
    mov ax, [bp + 0x6]
    cmp ax, [handle_count]
    jc short check_request
    mov ax, 0x6
    push ax
    call set_errno
    jmp near restore_read_frame
check_request:
    mov ax, [bp + 0xc]
    inc ax
    cmp ax, strict word 0x2
    jc short return_zero
    mov bx, [bp + 0x6]
    shl bx, 1
    test word [bx + handle_flags], 0x200
    jz short read_raw
return_zero:
    db 0x33, 0xc0 ; xor ax, ax
    jmp near restore_read_frame
read_raw:
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call read_handle
    add sp, byte 0x8
    mov [bp - 0x2], ax
    inc ax
    cmp ax, strict word 0x2
    jc short return_raw_count
    mov bx, [bp + 0x6]
    shl bx, 1
    test word [bx + handle_flags], 0x4000
    jnz short translate_buffer
return_raw_count:
    mov ax, [bp - 0x2]
    jmp short restore_read_frame
translate_buffer:
    mov cx, [bp - 0x2]
    les si, word [bp + 0x8]
    db 0x8b, 0xfe ; mov di, si
    db 0x8b, 0xde ; mov bx, si
    cld
next_input_byte:
    es lodsb
    cmp al, 0x1a
    jz short mark_dos_eof
    cmp al, 0xd
    jz short skip_carriage_return
    stosb
    loop next_input_byte
    jmp short check_translated_count
skip_carriage_return:
    loop next_input_byte
    push es
    push bx
    mov ax, 0x1
    push ax
    lea ax, [bp - 0x3]
    push ss
    push ax
    push word [bp + 0x6]
    nop
    push cs
    call read_handle
    add sp, byte 0x8
    pop bx
    pop es
    cld
    mov al, [bp - 0x3]
    stosb
check_translated_count:
    db 0x3b, 0xfb ; cmp di, bx
    jnz short finish_text_read
    jmp short read_raw
finish_text_read:
    jmp short compute_text_count
mark_dos_eof:
    push bx
    mov ax, 0x1
    push ax
    neg cx
    db 0x1b, 0xc0 ; sbb ax, ax
    push ax
    push cx
    push word [bp + 0x6]
    nop
    push cs
    call seek_handle
    add sp, byte 0x8
    mov bx, [bp + 0x6]
    shl bx, 1
    or word [bx + handle_flags], 0x200
    pop bx
compute_text_count:
    db 0x2b, 0xfb ; sub di, bx
    xchg ax, di
restore_read_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
