bits 16
org 0x2277

%define move_screen_words 0x12e3
%define bios_video 0x151a
%define read_cursor 0x2781
%define screen_columns 0x1370
%define screen_rows 0x136f
%define text_attribute 0x136c
%define video_segment 0x1375
%define bios_only 0x1371
%define direct_video 0x1377

; Convert a text-memory offset to packed BIOS row and column coordinates.
cell_to_cursor:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2
    mov ax, [bp + 0x4]
    shr ax, 1
    db 0x8b, 0xc8 ; mov cx, ax
    mov al, [screen_columns]
    mov ah, 0x0
    push ax
    db 0x8b, 0xc1 ; mov ax, cx
    db 0x33, 0xd2 ; xor dx, dx
    pop bx
    div bx
    db 0x8a, 0xd8 ; mov bl, al
    mov ah, 0x0
    mov dl, [screen_columns]
    mov dh, 0x0
    imul dx
    db 0x8a, 0xd1 ; mov dl, cl
    db 0x2a, 0xd0 ; sub dl, al
    mov [bp - 0x1], dl
    db 0x8a, 0xe3 ; mov ah, bl
    mov al, [bp - 0x1]
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0x4
position_cursor:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    les bx, word [bp + 0x8]
    mov dx, [es:bx]
    les bx, word [bp + 0x4]
    cmp dx, [es:bx]
    jz short advance_cursor
    mov bh, 0x0
    mov ah, 0x2
    call bios_video
    les bx, word [bp + 0x4]
    mov [es:bx], dx
advance_cursor:
    inc dl
    cmp dl, [screen_columns]
    jc short save_cursor
    inc dh
    mov dl, 0x0
save_cursor:
    les bx, word [bp + 0x8]
    mov [es:bx], dx
    pop bp
    ret word 0x8

; Move character and attribute words using BIOS calls when either endpoint is video memory.
move_words_via_bios:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0xc
    push si
    push di
    mov di, [bp + 0x4]
    call read_cursor
    mov [bp - 0x8], ax
    mov [bp - 0x6], ax
    mov ax, [bp + 0xc]
    cmp ax, [video_segment]
    jnz short source_is_not_video
    mov ax, 0x1
    jmp short save_source_flag
source_is_not_video:
    db 0x33, 0xc0 ; xor ax, ax
save_source_flag:
    mov [bp - 0xa], ax
    db 0x0b, 0xc0 ; or ax, ax
    jz short check_other_segment
    push word [bp + 0xc]
    push word [bp + 0xa]
    call cell_to_cursor
    mov [bp - 0x2], ax
check_other_segment:
    mov ax, [bp + 0x8]
    cmp ax, [video_segment]
    jnz short destination_is_not_video
    mov ax, 0x1
    jmp short save_destination_flag
destination_is_not_video:
    db 0x33, 0xc0 ; xor ax, ax
save_destination_flag:
    mov [bp - 0xc], ax
    db 0x0b, 0xc0 ; or ax, ax
    jz short check_word_count
    push word [bp + 0x8]
    push word [bp + 0x6]
    call cell_to_cursor
    mov [bp - 0x4], ax
    jmp short check_word_count
read_word:
    cmp word [bp - 0xc], 0x0
    jz short read_memory
    push ss
    lea ax, [bp - 0x4]
    push ax
    push ss
    lea ax, [bp - 0x6]
    push ax
    call position_cursor
    mov bh, 0x0
    mov ah, 0x8
    call bios_video
    db 0x8b, 0xf0 ; mov si, ax
    jmp short write_word
read_memory:
    les bx, word [bp + 0x6]
    mov si, [es:bx]
    add word [bp + 0x6], 0x2
write_word:
    cmp word [bp - 0xa], 0x0
    jz short write_memory
    push ss
    lea ax, [bp - 0x2]
    push ax
    push ss
    lea ax, [bp - 0x6]
    push ax
    call position_cursor
    db 0x8b, 0xc6 ; mov ax, si
    db 0x8a, 0xdc ; mov bl, ah
    mov cx, 0x1
    mov bh, 0x0
    mov ah, 0x9
    call bios_video
    jmp short check_word_count
write_memory:
    les bx, word [bp + 0xa]
    mov [es:bx], si
    add word [bp + 0xa], 0x2
check_word_count:
    db 0x8b, 0xc7 ; mov ax, di
    dec di
    db 0x0b, 0xc0 ; or ax, ax
    jnz short read_word
    mov dx, [bp - 0x8]
    mov bh, 0x0
    mov ah, 0x2
    call bios_video
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xa

; Select a direct memory move or a BIOS move.
move_video_words:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov dx, [bp + 0x4]
    mov al, [bios_only]
    mov ah, 0x0
    db 0x0b, 0xc0 ; or ax, ax
    jnz short use_bios
    cmp word [direct_video], 0x0
    jz short use_bios
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push word [bp + 0x6]
    push dx
    call move_screen_words
    jmp short return_video_move
use_bios:
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push word [bp + 0x6]
    push dx
    call move_words_via_bios
return_video_move:
    pop bp
    ret word 0xa
validate_rectangle:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push di
    mov bx, [bp + 0xa]
    mov si, [bp + 0x8]
    mov di, [bp + 0x6]
    mov al, [screen_columns]
    mov ah, 0x0
    db 0x8b, 0xc8 ; mov cx, ax
    mov al, [screen_rows]
    mov ah, 0x0
    db 0x8b, 0xd0 ; mov dx, ax
    db 0x3b, 0xd9 ; cmp bx, cx
    ja short invalid_rectangle
    db 0x3b, 0xf9 ; cmp di, cx
    ja short invalid_rectangle
    db 0x3b, 0xdf ; cmp bx, di
    jg short invalid_rectangle
    db 0x3b, 0xf2 ; cmp si, dx
    ja short invalid_rectangle
    cmp [bp + 0x4], dx
    ja short invalid_rectangle
    cmp si, [bp + 0x4]
    jg short invalid_rectangle
    db 0x0b, 0xdb ; or bx, bx
    jng short invalid_rectangle
    db 0x0b, 0xff ; or di, di
    jng short invalid_rectangle
    db 0x0b, 0xf6 ; or si, si
    jng short invalid_rectangle
    cmp word [bp + 0x4], 0x0
    jng short invalid_rectangle
    mov ax, 0x1
    jmp short return_rectangle
invalid_rectangle:
    db 0x33, 0xc0 ; xor ax, ax
return_rectangle:
    pop di
    pop si
    pop bp
    ret word 0x8
fill_blank_row:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov dx, [bp + 0x6]
    mov ch, [text_attribute]
    mov cl, 0x20
    jmp short check_blank_column
fill_cell:
    les bx, word [bp + 0x8]
    mov [es:bx], cx
    add word [bp + 0x8], 0x2
    inc dx
check_blank_column:
    cmp dx, [bp + 0x4]
    jng short fill_cell
    pop bp
    ret word 0x8
