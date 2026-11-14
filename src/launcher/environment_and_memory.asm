bits 16
org 0x3186

%define environment_vector 0x13b6
%define set_errno 0x700

; Return a far pointer to the value following NAME= in the environment.
get_environment:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 4
    push si
    push di
    les di, [bp + 6]
    mov ax, es
    db 0x0b, 0xc7 ; or ax, di
    jz short .missing
    mov al, 0
    mov ah, [es:di]
    mov cx, 0xffff
    cld
    repne scasb
    not cx
    dec cx
    jz short .missing
    les di, [environment_vector]
    mov [bp - 2], es
    mov bx, es
    db 0x0b, 0xdf ; or bx, di
    mov [bp - 4], di
    jnz short .inspect_entry
.missing:
    db 0x33, 0xd2, 0x33, 0xc0 ; return a null far pointer
    jmp short .done
.next:
    add word [bp - 4], byte 4
    les di, [bp - 4]
.inspect_entry:
    les di, [es:di]
    mov bx, es
    db 0x0b, 0xdf ; or bx, di
    jz short .missing
    mov al, [es:di]
    db 0x0a, 0xc0 ; or al, al
    jz short .missing
    db 0x3a, 0xe0 ; cmp ah, al
    jne short .next
    db 0x8b, 0xd9 ; mov bx, cx
    cmp byte [es:bx + di], '='
    jne short .next
    push ds
    lds si, [bp + 6]
    repe cmpsb
    pop ds
    db 0x87, 0xcb ; xchg cx, bx
    jne short .next
    inc di
    db 0x8b, 0xc7 ; mov ax, di
    mov dx, es
.done:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

copy_far_memory:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    mov dx, ds
    les di, [bp + 6]
    lds si, [bp + 10]
    mov cx, [bp + 14]
    shr cx, 1
    cld
    rep movsw
    jnc short .done
    movsb
.done:
    mov ds, dx
    mov dx, [bp + 8]
    mov ax, [bp + 6]
    pop di
    pop si
    pop bp
    retf

create_file:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push ds
    mov cx, [bp + 4]
    mov ah, 0x3c
    lds dx, [bp + 6]
    int 0x21
    pop ds
    jc short .failed
    jmp short .done
.failed:
    push ax
    call set_errno
.done:
    pop bp
    ret 6

truncate_at_current_position:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov bx, [bp + 4]
    db 0x2b, 0xc9, 0x2b, 0xd2 ; sub cx, cx / sub dx, dx
    mov ah, 0x40
    int 0x21
    pop bp
    ret 2
