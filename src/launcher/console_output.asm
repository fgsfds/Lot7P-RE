bits 16
org 0x1391

%define format_output 0xdfb
%define screen_cell 0x12be
%define move_screen_words 0x12e3
%define scroll_window 0x2460
%define read_cursor 0x2781

%define scroll_step 0x1366

%define left_column 0x1368

%define top_row 0x1369

%define right_column 0x136a

%define bottom_row 0x136b

%define text_attribute 0x136c

%define bios_only 0x1371

%define direct_video 0x1377

; Handle text and control characters from the formatter callback.
console_output:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x8
    push si
    mov si, [bp + 0x8]
    mov byte [bp - 0x5], 0x0
    call read_cursor
    mov ah, 0x0
    mov [bp - 0x2], ax
    call read_cursor
    mov cl, 0x8
    shr ax, cl
    mov ah, 0x0
    mov [bp - 0x4], ax
    jmp near check_character_count
read_character:
    les bx, word [bp + 0xa]
    inc word [bp + 0xa]
    mov al, [es:bx]
    mov [bp - 0x5], al
    mov ah, 0x0
    sub ax, strict word 7
    db 0x8b, 0xd8 ; mov bx, ax
    cmp bx, 0x6
    ja short printable_character
    shl bx, 1
    jmp word near [cs:bx + control_table]
bell:
    mov ah, 0xe
    mov al, 0x7
    call bios_video
    jmp short wrap_column
backspace:
    mov al, [left_column]
    mov ah, 0x0
    cmp ax, [bp - 0x2]
    jnl short wrap_column
    dec word [bp - 0x2]
    jmp short wrap_column
carriage_return:
    mov al, [left_column]
    mov ah, 0x0
    mov [bp - 0x2], ax
    jmp short wrap_column
line_feed:
    inc word [bp - 0x4]
    jmp short wrap_column
printable_character:
    mov al, [bios_only]
    mov ah, 0x0
    db 0x0b, 0xc0 ; or ax, ax
    jnz short bios_output
    cmp word [direct_video], 0x0
    jz short bios_output
    mov ah, [text_attribute]
    mov al, [bp - 0x5]
    mov [bp - 0x8], ax
    mov ax, [bp - 0x2]
    inc ax
    push ax
    mov ax, [bp - 0x4]
    inc ax
    push ax
    call screen_cell
    push dx
    push ax
    push ss
    lea ax, [bp - 0x8]
    push ax
    mov ax, 0x1
    push ax
    call move_screen_words
    jmp short advance_column
bios_output:
    mov dl, [bp - 0x2]
    mov dh, [bp - 0x4]
    mov ah, 0x2
    mov bh, 0x0
    call bios_video
    mov bl, [text_attribute]
    mov al, [bp - 0x5]
    mov ah, 0x9
    mov bh, 0x0
    mov cx, 0x1
    call bios_video
advance_column:
    inc word [bp - 0x2]
wrap_column:
    mov al, [right_column]
    mov ah, 0x0
    cmp ax, [bp - 0x2]
    jnl short check_scroll
    mov al, [left_column]
    mov ah, 0x0
    mov [bp - 0x2], ax
    mov ax, [scroll_step]
    add [bp - 0x4], ax
check_scroll:
    mov al, [bottom_row]
    mov ah, 0x0
    cmp ax, [bp - 0x4]
    jnl short check_character_count
    mov al, 0x6
    push ax
    mov al, [left_column]
    push ax
    mov al, [top_row]
    push ax
    mov al, [right_column]
    push ax
    mov al, [bottom_row]
    push ax
    mov al, 0x1
    push ax
    call scroll_window
    dec word [bp - 0x4]
check_character_count:
    db 0x8b, 0xc6 ; mov ax, si
    dec si
    db 0x0b, 0xc0 ; or ax, ax
    jz short update_cursor
    jmp near read_character
update_cursor:
    mov dl, [bp - 0x2]
    mov dh, [bp - 0x4]
    mov ah, 0x2
    mov bh, 0x0
    call bios_video
    mov al, [bp - 0x5]
    mov ah, 0x0
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret word 0xa
control_table:
    dw bell, backspace, printable_character, line_feed
    dw printable_character, printable_character, carriage_return

; Pass the caller's format and arguments to the buffered formatter.
console_printf:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ax, console_output
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    db 0x33, 0xd2 ; xor dx, dx
    push ax
    push dx
    push word [bp + 0x8]
    push word [bp + 0x6]
    lea ax, [bp + 0xa]
    push ax
    call format_output
    pop bp
    retf
string_prefix_equal:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    jmp short check_prefix_end
compare_character:
    les bx, word [bp + 0x4]
    inc word [bp + 0x4]
    mov al, [es:bx]
    les bx, word [bp + 0x8]
    inc word [bp + 0x8]
    cmp al, [es:bx]
    jz short check_prefix_end
    db 0x33, 0xc0 ; xor ax, ax
    jmp short return_comparison
check_prefix_end:
    les bx, word [bp + 0x4]
    cmp byte [es:bx], 0x0
    jnz short compare_character
    mov ax, 0x1
return_comparison:
    pop bp
    ret word 0x8
check_video_adapter:
    mov ah, 0x12
    mov bl, 0x10
    call bios_video
    db 0x8a, 0xc3 ; mov al, bl
    add al, 0xf0
    mov ah, 0x0
    ret

; Dispatch BIOS video calls and handle the extended text mode.
bios_video:
    push bp
    push ds
    push cx
    mov cx, 0x40
    mov ds, cx
    pop cx
    cmp ah, 0x0
    jz short set_video_mode
    cmp ah, 0xf
    jz short query_video_mode
ordinary_bios_call:
    int byte 0x10
    jmp short return_video
set_video_mode:
    cmp al, 0x2
    jz short standard_text_mode
    cmp al, 0x3
    jnz short check_extended_text_mode
standard_text_mode:
    push ax
    mov ax, 0x1a00
    int byte 0x10
    cmp al, 0x1a
    jz short set_standard_cursor
    and byte [0x87], 0xfe
set_standard_cursor:
    mov ah, 0x1
    mov cx, 0x607
    int byte 0x10
    pop ax
    jmp short ordinary_bios_call
check_extended_text_mode:
    cmp al, 0x40
    jnz short ordinary_bios_call
    mov bl, 0x10
    mov ah, 0x12
    int byte 0x10
    cmp bl, 0x10
    jz short return_video
    mov ax, 0x1112
    db 0x32, 0xdb ; xor bl, bl
    int byte 0x10
    mov ax, 0x1200
    mov bl, 0x20
    int byte 0x10
    mov ax, 0x1a00
    int byte 0x10
    cmp al, 0x1a
    jz short return_video
    or byte [0x87], 0x1
    mov ah, 0x1
    mov cx, 0x600
    int byte 0x10
    jmp short return_video
query_video_mode:
    int byte 0x10
    cmp al, 0x2
    jz short query_text_rows
    cmp al, 0x3
    jnz short return_video
query_text_rows:
    push ax
    call check_video_adapter
    db 0x0a, 0xc0 ; or al, al
    pop ax
    jz short return_video
    cmp byte [0x84], 0x18
    jz short return_video
    mov al, 0x40
return_video:
    pop ds
    pop bp
    ret
