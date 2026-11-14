bits 16
org 0x17a2

%define return_after_cleanup 0x665
%define set_errno 0x700

; This code is copied with its parameter area before DOS overlays the process image.
overlay_loader:
    db 0x33, 0xff ; xor di, di
    mov ax, cs
    mov ds, ax
    mov es, ax
    cli
    mov ss, ax
    lea sp, [di + 0x8f]
    sti
    push cx
    push dx
    mov ax, 0x4b03
    lea bx, [di + 0xfb]
    lea dx, [di + 0x91]
    int byte 0x21
    pop dx
    pop cx
    jc short overlay_load_failed
    db 0x33, 0xff ; xor di, di
    cli
    mov ss, word [di + 0xf1]
    mov sp, [di + 0xf3]
    sti
    db 0x8b, 0xec ; mov bp, sp
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    mov ax, [di + 0x8f]
    mov ds, ax
    mov es, ax
    mov [es:0x2], dx
    mov [es:0x2c], cx
    mov ax, [cs:di + 0xe1]
    jmp word far [cs:0xf7]
overlay_load_failed:
    mov ah, 0x40
    mov bx, 0x2
    mov cx, 0xf
    db 0x33, 0xd2 ; xor dx, dx
    int byte 0x21
    mov ax, 0x4c02
    int byte 0x21

overlay_entry: dw 0xff, 0
original_environment: dw 0
reuse_environment: db 1

; Size the child image, stage the loader and environment, and transfer control.
overlay_exec:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0xc
    cld
    push si
    push ds
    push di
    push es
    mov ax, [0x77]
    mov [cs:original_environment], ax
    mov ax, 0x3d00
    push ds
    lds dx, word [bp + 0x4]
    int byte 0x21
    pop ds
    mov [bp - 0x2], ax
    jnc short save_psp
    jmp near restore_failed_overlay
save_psp:
    mov es, word [0x7b]
    mov word [cs:0x1732], es
    mov ax, [es:0x2c]
    mov [bp - 0xc], ax
    mov di, 0x80
    push ds
    lds si, word [bp + 0x8]
    lodsb
    db 0x8b, 0xd6 ; mov dx, si
    stosb
    db 0x33, 0xc9 ; xor cx, cx
    db 0x8a, 0xc8 ; mov cl, al
    inc cx
    rep movsb
    mov ax, 0x2901
    db 0x8b, 0xf2 ; mov si, dx
    mov di, 0x5c
    int byte 0x21
    mov [cs:0x1784], al
scan_second_fcb:
    mov al, [si]
    cmp al, 0x20
    jz short parse_second_fcb
    cmp al, 0x9
    jz short parse_second_fcb
    cmp al, 0xd
    jz short parse_second_fcb
    inc si
    jmp short scan_second_fcb
parse_second_fcb:
    mov ax, 0x2901
    mov di, 0x6c
    int byte 0x21
    mov [cs:0x1785], al
    pop ds
    mov ah, 0x4a
    mov bx, 0xffff
    int byte 0x21
    cmp byte [0x7d], 0x3
    jnc short save_available_paragraphs
    sub bx, strict word 0x280
save_available_paragraphs:
    mov [bp - 0x4], bx
    mov ax, [bp + 0xc]
    mov dx, [bp + 0xe]
    db 0x8b, 0xd8 ; mov bx, ax
    db 0x0b, 0xda ; or bx, dx
    jnz short measure_environment
    db 0x33, 0xc0 ; xor ax, ax
    db 0x8b, 0xf8 ; mov di, ax
    jmp short save_environment_size
measure_environment:
    mov es, dx
    db 0x8b, 0xf8 ; mov di, ax
    push di
    mov cx, 0xffff
    db 0x33, 0xc0 ; xor ax, ax
scan_environment_entry:
    repne scasb
    cmp [es:di], al
    jnz short scan_environment_entry
    dec cx
    add di, byte 0x3
    repne scasb
    dec cx
    db 0x8b, 0xc1 ; mov ax, cx
    neg ax
    pop di
save_environment_size:
    mov [bp - 0xa], di
    mov word [bp - 0x8], es
    add ax, strict word 0xf
    mov cx, 0x4
    shr ax, cl
    mov [bp - 0x6], ax
    mov si, [0x77]
    dec si
    mov es, si
    cmp ax, [es:0x3]
    jna short measure_filename
    dec byte [cs:reuse_environment]
    inc ax
    sub [bp - 0x4], ax
measure_filename:
    lds si, word [bp + 0x4]
    push cs
    pop es
    mov di, 0x1734
read_extension:
    lodsb
    stosb
    db 0x0a, 0xc0 ; or al, al
    jnz short read_extension
    mov bx, [bp - 0x2]
    mov ax, [si - 0x5]
    or ah, 0x20
    push cs
    pop ds
    mov di, 0x16a3
    cmp ax, strict word 0x632e
    jnz short read_mz_header
    jmp short size_com_image
close_on_error:
    push ax
    mov ah, 0x3e
    mov bx, [bp - 0x2]
    int byte 0x21
    pop ax
    jmp near restore_failed_overlay
read_mz_header:
    mov ah, 0x3f
    mov cx, 0x18
    lea dx, [di + 0xe3]
    int byte 0x21
    jc short close_on_error
    cmp word [di + 0xe3], strict word 0x5a4d
    mov ax, 0xb
    jnz short close_on_error
    mov ax, [di + 0xe7]
    db 0x33, 0xd2 ; xor dx, dx
    db 0x8a, 0xd4 ; mov dl, ah
    db 0x8a, 0xe0 ; mov ah, al
    db 0x32, 0xc0 ; xor al, al
    shl ax, 1
    rcl dx, 1
    add ax, [di + 0xe5]
    adc dx, byte 0x0
    mov cx, 0x4
shift_mz_size:
    shr dx, 1
    rcr ax, 1
    loop shift_mz_size
    inc ax
    sub ax, [di + 0xeb]
    add ax, [di + 0xed]
    xchg ax, bx
    mov ax, [di + 0x8f]
    add ax, strict word 0x10
    add [di + 0xf9], ax
    add [di + 0xf1], ax
    xchg ax, bx
    jmp short save_load_segment
size_com_image:
    mov ax, 0x4202
    db 0x33, 0xc9 ; xor cx, cx
    db 0x33, 0xd2 ; xor dx, dx
    int byte 0x21
    mov cx, 0x4
shift_com_size:
    shr dx, 1
    rcr ax, 1
    loop shift_com_size
    inc ax
    xchg ax, bx
    mov ax, [di + 0x8f]
    mov [di + 0xf9], ax
    mov word [di + 0xf7], 0x100
    mov [di + 0xf1], ax
    add ax, strict word 0x10
    xchg ax, bx
save_load_segment:
    mov [di + 0xfb], bx
    mov [di + 0xfd], bx
    add ax, strict word 0x16
    cmp ax, [bp - 0x4]
    mov ax, 0x8
    jna short prepare_overlay_memory
    jmp near close_on_error
prepare_overlay_memory:
    mov ah, 0x3e
    mov bx, [bp - 0x2]
    int byte 0x21
    mov es, word [di + 0x8f]
    mov ah, 0x4a
    mov bx, [bp - 0x4]
    int byte 0x21
    jnc short install_overlay_loader
    jmp near close_on_error
install_overlay_loader:
    add bx, [di + 0x8f]
    db 0x8b, 0xd3 ; mov dx, bx
    sub bx, byte 0x17
    mov [cs:overlay_entry + 2], bx
    mov es, bx
    mov cx, 0xb0
    mov si, 0x16a3
    db 0x33, 0xff ; xor di, di
    rep movsw
    mov es, word [bp - 0xc]
    mov cx, [bp - 0x6]
    cmp byte [cs:reuse_environment], 0x0
    jnz short use_original_environment
    mov ah, 0x48
    db 0x8b, 0xd9 ; mov bx, cx
    int byte 0x21
    jc short restore_failed_overlay
    jmp short copy_environment
use_original_environment:
    mov ax, [cs:original_environment]
copy_environment:
    mov es, ax
    db 0x33, 0xff ; xor di, di
    lds si, word [bp - 0xa]
    db 0x03, 0xc9 ; add cx, cx
    db 0x03, 0xc9 ; add cx, cx
    db 0x03, 0xc9 ; add cx, cx
    rep movsw
    push es
    push dx
    push ds
    mov ds, word [cs:0x291]
    nop
    push cs
    call return_after_cleanup
    pop ds
    pop dx
    cmp byte [cs:reuse_environment], 0x0
    jnz short enter_overlay
    mov es, word [cs:original_environment]
    mov ah, 0x49
    int byte 0x21
enter_overlay:
    pop cx
    jmp word far [cs:overlay_entry]
restore_failed_overlay:
    pop es
    pop di
    pop ds
    pop si
    push ax
    call set_errno
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret
