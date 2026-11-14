bits 16
org 0x700

%define errno 0x7f
%define dos_errno 0x1286
%define dos_errno_map 0x1288
%define handle_flags 0x125a

set_errno:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 4]
    db 0x0b, 0xf6 ; or si, si
    jl short .library_error
    cmp si, byte 0x58
    jle short .translate
.unknown:
    mov si, 0x57
.translate:
    mov [dos_errno], si
    mov al, [si + dos_errno_map]
    cbw
    db 0x8b, 0xf0 ; mov si, ax
    jmp short .done
.library_error:
    neg si
    cmp si, byte 0x30
    jg short .unknown
    mov word [dos_errno], -1
.done:
    mov [errno], si
    mov ax, -1
    pop si
    pop bp
    ret 2

dos_error:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 4]
    push si
    call set_errno
    db 0x8b, 0xc6 ; mov ax, si
    pop si
    pop bp
    ret 2

is_device:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ax, 0x4400
    mov bx, [bp + 6]
    int 0x21
    xchg ax, dx
    and ax, strict word 0x80
    pop bp
    retf

; Convert a signed or unsigned 32-bit integer to a string in base 2 to 36.
format_integer:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 34
    push si
    push di
    push es
    les di, [bp + 10]
    mov bx, [bp + 8]
    cmp bx, byte 36
    ja short .terminate
    cmp bl, 2
    jb short .terminate
    mov ax, [bp + 14]
    mov cx, [bp + 16]
    db 0x0b, 0xc9 ; or cx, cx
    jge short .collect
    cmp byte [bp + 6], 0
    je short .collect
    mov byte [es:di], '-'
    inc di
    neg cx
    neg ax
    sbb cx, byte 0
.collect:
    lea si, [bp - 34]
    jcxz .divide_word
.divide_long:
    xchg ax, cx
    db 0x2b, 0xd2 ; sub dx, dx
    div bx
    xchg ax, cx
    div bx
    mov [ss:si], dl
    inc si
    jcxz .check_quotient
    jmp short .divide_long
.divide_word:
    db 0x2b, 0xd2 ; sub dx, dx
    div bx
    mov [ss:si], dl
    inc si
.check_quotient:
    db 0x0b, 0xc0 ; or ax, ax
    jnz short .divide_word
    lea cx, [bp - 34]
    neg cx
    db 0x03, 0xce ; add cx, si
    cld
.next_digit:
    dec si
    mov al, [ss:si]
    sub al, 10
    jae short .letter
    add al, '0' + 10
    jmp short .write
.letter:
    add al, [bp + 4]
.write:
    stosb
    loop .next_digit
.terminate:
    mov al, 0
    stosb
    pop es
    mov dx, [bp + 12]
    mov ax, [bp + 10]
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 14

format_unsigned_decimal:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    push word [bp + 8]
    push word [bp + 6]
    push word [bp + 4]
    mov ax, 10
    push ax
    mov al, 0
    push ax
    mov al, 'a'
    push ax
    call format_integer
    pop bp
    ret 6

seek_handle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov bx, [bp + 6]
    shl bx, 1
    and word [bx + handle_flags], 0xfdff
    mov ah, 0x42
    mov al, [bp + 12]
    mov bx, [bp + 6]
    mov cx, [bp + 10]
    mov dx, [bp + 8]
    int 0x21
    jc short .failed
    jmp short .done
.failed:
    push ax
    call set_errno
    cwd
.done:
    pop bp
    retf
