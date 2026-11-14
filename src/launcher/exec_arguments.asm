bits 16
org 0x293

%define far_strlen 0x3df3
%define allocate 0x1c83
%define copy_string_end 0x135d

%macro call_far_here 1
    nop
    push cs
    call %1
%endmacro

; Both builders use a cursor at BP-4 and stop on a null pointer or string.
%macro advance_argument 0
    les bx, [bp - 4]
    add word [bp - 4], byte 4
    push word [es:bx + 2]
    push word [es:bx]
%endmacro

%macro test_argument 2
    les bx, [bp - 4]
    mov ax, [es:bx]
    or ax, [es:bx + 2]
    jz short %1
    les bx, [es:bx]
    cmp byte [es:bx], 0
    jnz short %2
%endmacro

%macro set_argument_cursor 2
    mov ax, [bp + %1 + 2]
    mov dx, [bp + %1]
    %if %2
        add dx, byte %2
    %endif
    mov [bp - 2], ax
    mov [bp - 4], dx
%endmacro

%macro store_byte 2
    les bx, [bp + %1]
    mov byte [es:bx], %2
    inc word [bp + %1]
%endmacro

    dw 0xc004

register_atexit:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    cmp word [0x10ba], byte 32
    jne short .register
    mov ax, 1
    jmp short .done
.register:
    mov bx, [0x10ba]
    mov cl, 2
    shl bx, cl
    mov ax, [bp + 8]
    mov dx, [bp + 6]
    mov [bx + 0x13dc], ax
    mov [bx + 0x13da], dx
    inc word [0x10ba]
    db 0x33, 0xc0 ; xor ax, ax
.done:
    pop bp
    retf

build_command_tail:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 10
    mov word [bp - 6], 1
    set_argument_cursor 4, 0
    db 0x0b, 0xd0 ; or dx, ax
    jz short .allocate
    les bx, [bp - 4]
    add word [bp - 4], byte 4
    mov ax, [es:bx]
    or ax, [es:bx + 2]
    jz short .allocate
    jmp short .test_length
.measure:
    advance_argument
    call_far_here far_strlen
    pop cx
    pop cx
    inc ax
    db 0x8b, 0xd0 ; mov dx, ax
    mov ax, [bp - 6]
    db 0x03, 0xc2 ; add ax, dx
    cmp ax, strict word 127
    jbe short .accumulate
    jmp near .fail
.accumulate:
    add [bp - 6], dx
.test_length:
    test_argument .allocate, .measure
.allocate:
    inc word [bp - 6]
    push word [bp - 6]
    call_far_here allocate
    pop cx
    mov [bp - 8], dx
    mov [bp - 10], ax
    db 0x0b, 0xc2 ; or ax, dx
    jz short .fail
    les bx, [bp - 10]
    inc word [bp - 10]
    mov al, [bp - 6]
    add al, 0xfe
    mov [es:bx], al
    db 0x0a, 0xc0 ; or al, al
    jz short .terminate
    set_argument_cursor 4, 4
    jmp short .test_copy
.copy:
    store_byte -10, ' '
    advance_argument
    push word [bp - 8]
    push word [bp - 10]
    call_far_here copy_string_end
    add sp, byte 8
    mov [bp - 8], dx
    mov [bp - 10], ax
.test_copy:
    test_argument .terminate, .copy
.terminate:
    store_byte -10, 13
    mov dx, [bp - 8]
    mov ax, [bp - 10]
    sub ax, [bp - 6]
    jmp short .done
.fail:
    db 0x33, 0xd2, 0x33, 0xc0 ; return a null far pointer
.done:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 4

build_environment:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 8
    push si
    mov si, 1
    set_argument_cursor 12, 0
    db 0x0b, 0xd0 ; or dx, ax
    jz short .measure_path
    db 0x33, 0xf6 ; xor si, si
    jmp short .test_length
.measure:
    advance_argument
    call_far_here far_strlen
    pop cx
    pop cx
    inc ax
    db 0x03, 0xf0 ; add si, ax
.test_length:
    test_argument .measure_path, .measure
.measure_path:
    inc si
    mov ax, [bp + 8]
    or ax, [bp + 10]
    jz short .check_size
    push word [bp + 10]
    push word [bp + 8]
    call_far_here far_strlen
    pop cx
    pop cx
    add ax, strict word 3
    db 0x03, 0xf0 ; add si, ax
.check_size:
    cmp si, 0x2000
    jb short .allocate
    jmp near .fail
.allocate:
    db 0x8b, 0xc6 ; mov ax, si
    add ax, strict word 15
    push ax
    call_far_here allocate
    pop cx
    mov [bp - 6], dx
    mov [bp - 8], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short .align
    jmp near .fail
.align:
    les bx, [bp + 4]
    mov ax, [bp - 6]
    mov dx, [bp - 8]
    mov [es:bx + 2], ax
    mov [es:bx], dx
    add word [bp - 8], byte 15
    and word [bp - 8], byte -16
    set_argument_cursor 12, 0
    db 0x0b, 0xd0 ; or dx, ax
    jz short .empty
    les bx, [bp - 4]
    mov ax, [es:bx]
    or ax, [es:bx + 2]
    jz short .empty
    jmp short .test_copy
.copy:
    advance_argument
    push word [bp - 6]
    push word [bp - 8]
    call_far_here copy_string_end
    add sp, byte 8
    mov [bp - 6], dx
    mov [bp - 8], ax
    store_byte -8, 0
.test_copy:
    test_argument .terminate, .copy
    jmp short .terminate
.empty:
    store_byte -8, 0
.terminate:
    store_byte -8, 0
    mov ax, [bp + 8]
    or ax, [bp + 10]
    jz short .result
    les bx, [bp - 8]
    mov word [es:bx], 1
    add word [bp - 8], byte 2
    push word [bp + 10]
    push word [bp + 8]
    push word [bp - 6]
    push word [bp - 8]
    call_far_here copy_string_end
    add sp, byte 8
    mov [bp - 6], dx
    mov [bp - 8], ax
    store_byte -8, 0
.result:
    mov dx, [bp - 6]
    mov ax, [bp - 8]
    db 0x2b, 0xc6 ; sub ax, si
    jmp short .done
.fail:
    db 0x33, 0xd2, 0x33, 0xc0 ; return a null far pointer
.done:
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 12
