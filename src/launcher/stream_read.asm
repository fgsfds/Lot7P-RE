bits 16
org 0x2c5a

%define huge_add 0x6a0
%define multiply_long 0x8dd
%define read_handle 0x915
%define refill_and_read 0x3074

; Read bytes through the stream buffer, returning the unread count.
read_stream_bytes:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    jmp near check_remaining_bytes
measure_chunk:
    inc word [bp + 0x8]
    les bx, word [bp + 0x4]
    mov ax, [es:bx + 0x6]
    cmp ax, [bp + 0x8]
    jna short use_buffer_size
    mov ax, [bp + 0x8]
    jmp short save_chunk_size
use_buffer_size:
    les bx, word [bp + 0x4]
    mov ax, [es:bx + 0x6]
save_chunk_size:
    db 0x8b, 0xf8 ; mov di, ax
    les bx, word [bp + 0x4]
    test word [es:bx + 0x2], 0x40
    jz short read_next_byte
    cmp word [es:bx + 0x6], 0x0
    jz short read_next_byte
    mov ax, [es:bx + 0x6]
    cmp ax, [bp + 0x8]
    jnc short read_next_byte
    cmp word [es:bx], 0x0
    jnz short read_next_byte
    dec word [bp + 0x8]
    db 0x33, 0xff ; xor di, di
    jmp short check_full_block
add_full_block:
    les bx, word [bp + 0x4]
    add di, [es:bx + 0x6]
    mov ax, [es:bx + 0x6]
    sub [bp + 0x8], ax
check_full_block:
    les bx, word [bp + 0x4]
    mov ax, [es:bx + 0x6]
    cmp ax, [bp + 0x8]
    jna short add_full_block
    push di
    push word [bp + 0xc]
    push word [bp + 0xa]
    mov al, [es:bx + 0x4]
    cbw
    push ax
    nop
    push cs
    call read_handle
    add sp, byte 0x8
    db 0x8b, 0xd0 ; mov dx, ax
    add [bp + 0xa], dx
    db 0x3b, 0xd7 ; cmp dx, di
    jz short check_remaining_bytes
    db 0x8b, 0xc7 ; mov ax, di
    db 0x2b, 0xc2 ; sub ax, dx
    add [bp + 0x8], ax
set_stream_eof:
    les bx, word [bp + 0x4]
    or word [es:bx + 0x2], 0x20
    jmp short return_remaining
store_input_byte:
    les bx, word [bp + 0xa]
    mov [es:bx], dl
    inc word [bp + 0xa]
read_next_byte:
    dec word [bp + 0x8]
    mov ax, [bp + 0x8]
    db 0x0b, 0xc0 ; or ax, ax
    jz short check_read_error
    dec di
    jz short check_read_error
    les bx, word [bp + 0x4]
    dec word [es:bx]
    jl short refill_stream
    mov ax, [es:bx + 0xe]
    mov si, [es:bx + 0xc]
    inc word [es:bx + 0xc]
    mov es, ax
    mov al, [es:si]
    mov ah, 0x0
    jmp short check_input_byte
refill_stream:
    push word [bp + 0x6]
    push word [bp + 0x4]
    nop
    push cs
    call refill_and_read
    pop cx
    pop cx
check_input_byte:
    db 0x8b, 0xd0 ; mov dx, ax
    cmp ax, strict word 0xffff
    jnz short store_input_byte
check_read_error:
    cmp dx, byte -1
    jz short set_stream_eof
check_remaining_bytes:
    cmp word [bp + 0x8], 0x0
    jz short return_remaining
    jmp near measure_chunk
return_remaining:
    mov ax, [bp + 0x8]
    pop di
    pop si
    pop bp
    ret word 0xa

; Read whole elements and use huge-pointer stepping for large transfers.
fread:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    push di
    mov di, [bp + 0xa]
    db 0x0b, 0xff ; or di, di
    jnz short compute_read_size
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_fread
compute_read_size:
    db 0x8b, 0xdf ; mov bx, di
    db 0x33, 0xc9 ; xor cx, cx
    mov ax, [bp + 0xc]
    db 0x33, 0xd2 ; xor dx, dx
    call multiply_long
    mov [bp - 0x2], dx
    mov [bp - 0x4], ax
    cmp dx, byte 0x1
    ja short read_multiple_blocks
    jc short read_single_block
    db 0x0b, 0xc0 ; or ax, ax
    jnc short read_multiple_blocks
read_single_block:
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp - 0x4]
    push word [bp + 0x10]
    push word [bp + 0xe]
    call read_stream_bytes
    mov dx, [bp - 0x4]
    db 0x2b, 0xd0 ; sub dx, ax
    push dx
    db 0x33, 0xd2 ; xor dx, dx
    pop ax
    div di
    jmp short return_fread
read_multiple_blocks:
    mov si, [bp + 0xc]
    inc si
    jmp short next_element
advance_destination:
    db 0x8b, 0xdf ; mov bx, di
    db 0x33, 0xc9 ; xor cx, cx
    mov dx, [bp + 0x8]
    mov ax, [bp + 0x6]
    call huge_add
    mov [bp + 0x8], dx
    mov [bp + 0x6], ax
next_element:
    dec si
    db 0x8b, 0xc6 ; mov ax, si
    db 0x0b, 0xc0 ; or ax, ax
    jz short count_elements
    push word [bp + 0x8]
    push word [bp + 0x6]
    push di
    push word [bp + 0x10]
    push word [bp + 0xe]
    call read_stream_bytes
    db 0x0b, 0xc0 ; or ax, ax
    jz short advance_destination
count_elements:
    mov ax, [bp + 0xc]
    db 0x2b, 0xc6 ; sub ax, si
return_fread:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
