bits 16
org 0x2460

%define bios_video 0x151a
%define put_text 0x2009
%define get_text 0x205f
%define move_text 0x21bf
%define fill_blank_row 0x243e
%define text_attribute 0x136c
%define bios_only 0x1371
%define direct_video 0x1377

; Scroll a text window and fill the newly exposed row.
scroll_window:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0xa0
    mov al, [bios_only]
    mov ah, 0x0
    db 0x0b, 0xc0 ; or ax, ax
    jz short check_direct_video
    jmp near bios_scroll
check_direct_video:
    cmp word [direct_video], 0x0
    jnz short check_scroll_rows
    jmp near bios_scroll
check_scroll_rows:
    cmp byte [bp + 0x4], 0x1
    jz short convert_coordinates
    jmp near bios_scroll
convert_coordinates:
    inc byte [bp + 0xc]
    inc byte [bp + 0xa]
    inc byte [bp + 0x8]
    inc byte [bp + 0x6]
    cmp byte [bp + 0xe], 0x6
    jz short scroll_up
    jmp near scroll_down
scroll_up:
    mov al, [bp + 0xa]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x6]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xa]
    mov ah, 0x0
    inc ax
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    nop
    push cs
    call move_text
    add sp, 0xc
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0x6]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x6]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    nop
    push cs
    call put_text
    add sp, 0xc
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    call fill_blank_row
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0x6]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x6]
read_edge_row:
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    nop
    push cs
    call get_text
    add sp, 0xc
    jmp near return_scroll
scroll_down:
    mov al, [bp + 0xa]
    mov ah, 0x0
    inc ax
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x6]
    mov ah, 0x0
    dec ax
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xa]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    nop
    push cs
    call move_text
    add sp, 0xc
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0xa]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xa]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    nop
    push cs
    call put_text
    add sp, 0xc
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0xc]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    call fill_blank_row
    push ss
    lea ax, [bp - 0xa0]
    push ax
    mov al, [bp + 0xa]
    mov ah, 0x0
    push ax
    mov al, [bp + 0x8]
    mov ah, 0x0
    push ax
    mov al, [bp + 0xa]
    jmp near read_edge_row
bios_scroll:
    mov bh, [text_attribute]
    mov ah, [bp + 0xe]
    mov al, [bp + 0x4]
    mov ch, [bp + 0xa]
    mov cl, [bp + 0xc]
    mov dh, [bp + 0x6]
    mov dl, [bp + 0x8]
    call bios_video
return_scroll:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xc
