bits 16
org 0x15a5

%define bios_video 0x151a
%define check_video_adapter 0x150c
%define string_prefix_equal 0x14df
%define out_of_memory 0x27a
%define current_mode 0x136e
%define screen_rows 0x136f
%define screen_columns 0x1370
%define bios_only 0x1371
%define retrace_sync 0x1372
%define screen_origin 0x1373
%define video_segment 0x1375

; Initialize the console from the current BIOS mode and screen attribute.
initialize_console:
    mov ah, 0xf
    call bios_video
    push ax
    call set_console_mode
    pop cx
    mov ah, 8
    mov bh, 0
    call bios_video
    and ah, 0x7f
    mov [0x136d], ah
    mov [0x136c], ah
    ret

set_console_mode:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov al, [bp + 4]
    mov [current_mode], al
    mov ah, 0xf
    call bios_video
    mov [screen_columns], ah
    cmp al, [current_mode]
    je short .check_mode
    mov al, [current_mode]
    mov ah, 0
    call bios_video
    mov ah, 0xf
    call bios_video
    mov [current_mode], al
    mov [screen_columns], ah
.check_mode:
    cmp byte [current_mode], 3
    jbe short .direct_mode
    cmp byte [current_mode], 0x40
    jae short .direct_mode
    cmp byte [current_mode], 7
    je short .direct_mode
    mov ax, 1
    jmp short .store_mode
.direct_mode:
    db 0x33, 0xc0 ; xor ax, ax
.store_mode:
    mov [bios_only], al
    cmp byte [current_mode], 0x40
    je short .read_rows
    mov al, 25
    jmp short .store_rows
.read_rows:
    mov ax, 0x40
    mov es, ax
    mov al, [es:0x84]
    inc al
.store_rows:
    mov [screen_rows], al
    cmp byte [current_mode], 7
    je short .skip_retrace_sync
    mov ax, 0xf000
    mov dx, 0xffea
    push ax
    push dx
    push ds
    mov ax, 0x1379
    push ax
    call string_prefix_equal
    db 0x0b, 0xc0 ; or ax, ax
    jnz short .skip_retrace_sync
    call check_video_adapter
    db 0x0b, 0xc0 ; or ax, ax
    jnz short .skip_retrace_sync
    mov ax, 1
    jmp short .store_retrace_mode
.skip_retrace_sync:
    db 0x33, 0xc0 ; xor ax, ax
.store_retrace_mode:
    mov [retrace_sync], al
    cmp byte [current_mode], 7
    jne short .color_segment
    mov ax, 0xb000
    jmp short .set_segment
.color_segment:
    mov ax, 0xb800
.set_segment:
    mov [video_segment], ax
    mov word [screen_origin], 0
    mov al, 0
    mov [0x1369], al
    mov [0x1368], al
    mov al, [screen_columns]
    add al, 0xff
    mov [0x136a], al
    mov al, [screen_rows]
    add al, 0xff
    mov [0x136b], al
    pop bp
    ret

; Error handlers used when floating-point formatting support is absent.
missing_printf_float:
    mov dx, 0x1380
    jmp short missing_float
missing_scanf_float:
    mov dx, 0x1385
missing_float:
    mov cx, 5
    mov ah, 0x40
    mov bx, 2
    int 0x21
    mov cx, 0x27
    mov dx, 0x138a
    mov ah, 0x40
    int 0x21
    jmp near out_of_memory

    times 0xff db 0
