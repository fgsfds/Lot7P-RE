bits 16
org 0x3d8b


; Append a far string, copying word pairs where possible.
append_far_string:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    cld
    push ds
    les di, word [bp + 0x6]
    db 0x8b, 0xd7 ; mov dx, di
    db 0x32, 0xc0 ; xor al, al
    mov cx, 0xffff
    repne scasb
    push es
    lea si, [di - 0x1]
    les di, word [bp + 0xa]
    mov cx, 0xffff
    repne scasb
    not cx
    db 0x2b, 0xf9 ; sub di, cx
    push es
    pop ds
    pop es
    db 0x87, 0xf7 ; xchg si, di
    test si, 0x1
    jz short copy_pairs
    movsb
    dec cx
copy_pairs:
    shr cx, 1
    rep movsw
    jnc short return_destination
    movsb
return_destination:
    xchg ax, dx
    mov dx, es
    pop ds
    pop di
    pop si
    pop bp
    retf

; Copy the source including its terminating NUL.
copy_far_string:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    cld
    les di, word [bp + 0xa]
    db 0x8b, 0xf7 ; mov si, di
    db 0x32, 0xc0 ; xor al, al
    mov cx, 0xffff
    repne scasb
    not cx
    push ds
    mov ax, es
    mov ds, ax
    les di, word [bp + 0x6]
    rep movsb
    pop ds
    mov dx, [bp + 0x8]
    mov ax, [bp + 0x6]
    pop di
    pop si
    pop bp
    retf

; An all-zero far pointer has length zero.
far_strlen:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push di
    les di, word [bp + 0x6]
    db 0x33, 0xc0 ; xor ax, ax
    cmp ax, [bp + 0x8]
    jnz short scan_zero
    db 0x3b, 0xc7 ; cmp ax, di
    jz short return_length
scan_zero:
    cld
    mov cx, 0xffff
    repne scasb
    xchg ax, cx
    not ax
    dec ax
return_length:
    pop di
    pop bp
    retf

; Copy at most the requested length and zero-fill the remainder.
copy_far_string_n:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    cld
    les di, word [bp + 0xa]
    db 0x8b, 0xf7 ; mov si, di
    db 0x32, 0xc0 ; xor al, al
    mov bx, [bp + 0xe]
    db 0x8b, 0xcb ; mov cx, bx
    repne scasb
    db 0x2b, 0xd9 ; sub bx, cx
    push ds
    mov di, es
    mov ds, di
    les di, word [bp + 0x6]
    db 0x87, 0xcb ; xchg cx, bx
    rep movsb
    db 0x8b, 0xcb ; mov cx, bx
    rep stosb
    pop ds
    mov dx, [bp + 0x8]
    mov ax, [bp + 0x6]
    pop di
    pop si
    pop bp
    retf
