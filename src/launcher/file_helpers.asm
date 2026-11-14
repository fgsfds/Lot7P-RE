bits 16
org 0x827

%define copy_string_end 0x135d
%define append_string 0x3d8b
%define format_unsigned_decimal 0x7de
%define get_attributes 0x527
%define set_errno 0x700

%macro call_far_here 1
    nop
    push cs
    call %1
%endmacro

format_temporary_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ax, [bp + 10]
    or ax, [bp + 12]
    jnz short .destination
    mov [bp + 12], ds
    mov word [bp + 10], 0x145a
.destination:
    push word [bp + 4]
    mov ax, [bp + 6]
    or ax, [bp + 8]
    jnz short .prefix
    mov dx, ds
    mov ax, 0x12e2
    jmp short .copy_prefix
.prefix:
    mov dx, [bp + 8]
    mov ax, [bp + 6]
.copy_prefix:
    push dx
    push ax
    push word [bp + 12]
    push word [bp + 10]
    call_far_here copy_string_end
    add sp, byte 8
    push dx
    push ax
    call format_unsigned_decimal
    push ds
    mov ax, 0x12e6
    push ax
    push word [bp + 12]
    push word [bp + 10]
    call_far_here append_string
    add sp, byte 8
    mov dx, [bp + 12]
    mov ax, [bp + 10]
    pop bp
    ret 10

find_unused_temporary_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 2
.next:
    push word [bp + 10]
    push word [bp + 8]
    db 0x33, 0xc0, 0x33, 0xd2 ; xor ax, ax / xor dx, dx
    push ax
    push dx
    les bx, [bp + 4]
    cmp word [es:bx], byte -1
    jne short .increment
    mov ax, 2
    jmp short .advance
.increment:
    mov ax, 1
.advance:
    les bx, [bp + 4]
    add [es:bx], ax
    mov ax, [es:bx]
    push ax
    call format_temporary_path
    mov [bp + 10], dx
    mov [bp + 8], ax
    push ss
    lea ax, [bp - 2]
    push ax
    push word [bp + 10]
    push word [bp + 8]
    call_far_here get_attributes
    add sp, byte 8
    db 0x0b, 0xc0 ; or ax, ax
    jz short .next
    mov dx, [bp + 10]
    mov ax, [bp + 8]
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 8

multiply_long:
    push si
    xchg ax, si
    xchg ax, dx
    test ax, ax
    jz short .right_high
    mul bx
.right_high:
    jcxz .low_words
    xchg ax, cx
    mul si
    db 0x03, 0xc1 ; add ax, cx
.low_words:
    xchg ax, si
    mul bx
    db 0x03, 0xd6 ; add dx, si
    pop si
    ret

compare_huge_pointers:
    push cx
    db 0x8a, 0xe8 ; mov ch, al
    mov cl, 4
    shr ax, cl
    db 0x03, 0xd0 ; add dx, ax
    db 0x8a, 0xc5, 0x8a, 0xe3 ; mov al, ch / mov ah, bl
    shr bx, cl
    pop cx
    db 0x03, 0xcb, 0x8a, 0xdc ; add cx, bx / mov bl, ah
    and ax, strict word 15
    and bx, byte 15
    db 0x3b, 0xd1 ; cmp dx, cx
    jne short .done
    db 0x3b, 0xc3 ; cmp ax, bx
.done:
    ret

read_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov bx, [bp + 6]
    shl bx, 1
    test word [bx + 0x125a], 2
    jz short .read
    mov ax, 5
    push ax
    jmp short .report_error
.read:
    push ds
    mov ah, 0x3f
    mov bx, [bp + 6]
    mov cx, [bp + 12]
    lds dx, [bp + 8]
    int 0x21
    pop ds
    jc short .failed
    jmp short .done
.failed:
    push ax
.report_error:
    call set_errno
.done:
    pop bp
    retf

copy_uppercase:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    push ds
    lds si, [bp + 4]
    les di, [bp + 8]
    cld
.next:
    lodsb
    cmp al, 'a'
    jb short .write
    cmp al, 'z'
    ja short .write
    sub al, 'a' - 'A'
.write:
    stosb
    db 0x0a, 0xc0 ; or al, al
    jnz short .next
    dec di
    xchg ax, di
    pop ds
    mov dx, es
    pop di
    pop si
    pop bp
    ret 8
