bits 16
org 0x37e8

%define release_memory 0x1b79
%define allocate 0x1c83

%define environment_vector 0x13b6
%define environment_capacity 0x79

; Replace an environment entry or expand the far-pointer table to append one.
put_environment:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    push di
    les di, word [bp + 0x6]
    mov ax, es
    db 0x0b, 0xc7 ; or ax, di
    jz short environment_error
    mov ah, [es:di]
    mov al, 0x3d
    mov cx, 0xffff
    cld
    repne scasb
    not cx
    dec cx
    jz short environment_error
    les di, word [environment_vector]
    mov word [bp - 0x2], es
    mov bx, es
    db 0x0b, 0xdf ; or bx, di
    mov [bp - 0x4], di
    jnz short inspect_entry
environment_error:
    mov ax, 0xffff
    jmp near return_environment
next_entry:
    add word [bp - 0x4], 0x4
    les di, word [bp - 0x4]
inspect_entry:
    les di, word [es:di]
    mov bx, es
    db 0x0b, 0xdf ; or bx, di
    jz short reserve_entry
    mov al, [es:di]
    db 0x0a, 0xc0 ; or al, al
    jz short reserve_entry
    db 0x3a, 0xe0 ; cmp ah, al
    jnz short next_entry
    db 0x8b, 0xd9 ; mov bx, cx
    cmp byte [es:bx+di], 0x3d
    jnz short next_entry
    push ds
    lds si, word [bp + 0x6]
    repe cmpsb
    pop ds
    db 0x87, 0xcb ; xchg cx, bx
    jnz short next_entry
    les di, word [bp - 0x4]
    mov ax, [bp + 0x6]
    mov [es:di], ax
    mov ax, [bp + 0x8]
    mov [es:di + 0x2], ax
    jmp short environment_success
reserve_entry:
    mov bx, [bp - 0x4]
    sub bx, [environment_vector]
    add bx, byte 0x4
    cmp bx, [environment_capacity]
    jc short insert_entry
    add bx, byte 0x10
    push bx
    nop
    push cs
    call allocate
    pop cx
    db 0x8b, 0xf8 ; mov di, ax
    mov es, dx
    db 0x8b, 0xd8 ; mov bx, ax
    db 0x0b, 0xda ; or bx, dx
    jz short environment_error
    xchg cx, [environment_capacity]
    push cx
    push ds
    lds si, word [environment_vector]
    rep movsb
    pop ds
    xchg ax, [environment_vector]
    xchg dx, [environment_vector + 2]
    push dx
    push ax
    nop
    push cs
    call release_memory
    add sp, byte 0x4
    pop bx
insert_entry:
    les di, word [environment_vector]
    mov ax, [bp + 0x6]
    xchg ax, [es:bx+di - 0x4]
    mov [es:bx+di], ax
    mov ax, [bp + 0x8]
    xchg ax, [es:bx+di - 0x2]
    mov [es:bx+di + 0x2], ax
environment_success:
    db 0x33, 0xc0 ; xor ax, ax
return_environment:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
