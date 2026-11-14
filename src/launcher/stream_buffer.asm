bits 16
org 0x3995

%define release_memory 0x1b79
%define allocate 0x1c83
%define seek_stream 0x2e5e
%define copy_far_string 0x3dca
%define far_strlen 0x3df3
%define copy_far_string_n 0x3e12

%define stdin_configured 0x13bc
%define stdout_configured 0x13be
%define flush_hook 0x10bc

; Validate and install a stream buffer, freeing any buffer owned by the runtime.
set_stream_buffer:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    mov di, [bp + 0xe]
    mov si, [bp + 0x10]
    les bx, word [bp + 0x6]
    mov ax, [es:bx + 0x12]
    cmp ax, [bp + 0x6]
    jnz short buffer_error
    cmp di, byte 0x2
    jg short buffer_error
    cmp si, strict word 0x7fff
    jna short check_stdout
buffer_error:
    mov ax, 0xffff
    jmp near return_buffer
check_stdout:
    cmp word [stdout_configured], 0x0
    jnz short check_stdin
    cmp word [bp + 0x6], strict word 0x10dc
    jnz short check_stdin
    mov word [stdout_configured], 0x1
    jmp short flush_old_buffer
check_stdin:
    cmp word [stdin_configured], 0x0
    jnz short flush_old_buffer
    cmp word [bp + 0x6], strict word 0x10c8
    jnz short flush_old_buffer
    mov word [stdin_configured], 0x1
flush_old_buffer:
    les bx, word [bp + 0x6]
    cmp word [es:bx], 0x0
    jz short release_old_buffer
    mov ax, 0x1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push word [bp + 0x8]
    push bx
    nop
    push cs
    call seek_stream
    add sp, byte 0xa
release_old_buffer:
    les bx, word [bp + 0x6]
    test word [es:bx + 0x2], 0x4
    jz short reset_buffer_fields
    push word [es:bx + 0xa]
    push word [es:bx + 0x8]
    nop
    push cs
    call release_memory
    pop cx
    pop cx
reset_buffer_fields:
    les bx, word [bp + 0x6]
    and word [es:bx + 0x2], -13
    mov word [es:bx + 0x6], 0x0
    mov ax, [bp + 0x8]
    mov dx, [bp + 0x6]
    add dx, byte 0x5
    mov [es:bx + 0xa], ax
    mov [es:bx + 0x8], dx
    mov [es:bx + 0xe], ax
    mov [es:bx + 0xc], dx
    cmp di, byte 0x2
    jz short buffer_success
    db 0x0b, 0xf6 ; or si, si
    jna short buffer_success
    mov word [flush_hook + 2], 0x0
    mov word [flush_hook], 0x400d
    mov ax, [bp + 0xa]
    or ax, [bp + 0xc]
    jnz short install_buffer
    push si
    nop
    push cs
    call allocate
    pop cx
    mov [bp + 0xc], dx
    mov [bp + 0xa], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short mark_owned_buffer
    jmp near buffer_error
mark_owned_buffer:
    les bx, word [bp + 0x6]
    or word [es:bx + 0x2], 0x4
    jmp short install_buffer
    jmp near buffer_error
install_buffer:
    les bx, word [bp + 0x6]
    mov ax, [bp + 0xc]
    mov dx, [bp + 0xa]
    mov [es:bx + 0xe], ax
    mov [es:bx + 0xc], dx
    mov [es:bx + 0xa], ax
    mov [es:bx + 0x8], dx
    mov [es:bx + 0x6], si
    cmp di, byte 0x1
    jnz short buffer_success
    or word [es:bx + 0x2], 0x8
buffer_success:
    db 0x33, 0xc0 ; xor ax, ax
return_buffer:
    pop di
    pop si
    pop bp
    retf

; Copy a path component into an optionally supplied bounded buffer.
copy_path_component:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 0x4]
    mov ax, [bp + 0xa]
    or ax, [bp + 0xc]
    jz short return_component
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call far_strlen
    pop cx
    pop cx
    db 0x3b, 0xc6 ; cmp ax, si
    jc short copy_short_component
    push si
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp + 0xc]
    push word [bp + 0xa]
    nop
    push cs
    call copy_far_string_n
    add sp, byte 0xa
    les bx, word [bp + 0xa]
    db 0x03, 0xde ; add bx, si
    mov byte [es:bx], 0x0
    jmp short return_component
copy_short_component:
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp + 0xc]
    push word [bp + 0xa]
    nop
    push cs
    call copy_far_string
    add sp, byte 0x8
return_component:
    pop si
    pop bp
    ret word 0xa

; Recognize a standalone dot from its preceding path delimiter.
is_dot_component:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x2
    les bx, word [bp + 0x4]
    cmp byte [es:bx - 0x1], 0x2e
    jnz short inspect_previous_byte
    dec word [bp + 0x4]
inspect_previous_byte:
    dec word [bp + 0x4]
    les bx, word [bp + 0x4]
    mov al, [es:bx]
    cbw
    mov [bp - 0x2], ax
    mov cx, 0x4
    mov bx, delimiter_table
compare_delimiter:
    mov ax, [cs:bx]
    cmp ax, [bp - 0x2]
    jz short dispatch_delimiter
    add bx, byte 0x2
    loop compare_delimiter
    jmp short dot_component_missing
dispatch_delimiter:
    jmp word near [cs:bx + 0x8]
check_drive_prefix:
    les bx, word [bp + 0x4]
    cmp byte [es:bx - 0x2], 0x0
    jnz short dot_component_missing
dot_component_found:
    mov ax, 0x1
    jmp short return_dot_component
dot_component_missing:
    db 0x33, 0xc0 ; xor ax, ax
return_dot_component:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0x4

delimiter_table:
    dw 0, '/', ':', 0x5c
    dw dot_component_found, dot_component_found, check_drive_prefix, dot_component_found
