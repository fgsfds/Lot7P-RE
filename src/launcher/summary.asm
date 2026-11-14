bits 16
org 0x4045

%define stack_limit 0x12fc
%define screen_cells 0x94
%define text_memory 0x1034
%define clear_with_newlines 0x103e
%define screen_rows 25
%define screen_columns 80
%define row_stride screen_columns * 2

%macro load_text_row 0
    mov ax, [bp - 8]
    add ax, [bp - 2]
    mov dx, row_stride
    imul dx
    les bx, [text_memory]
    db 0x03, 0xd8 ; add bx, ax
%endmacro

report_summary:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 12
    push si
    push di
    cmp [stack_limit], sp
    ja short .stack_ready
    call 0:0x276f
.stack_ready:
    mov word [bp - 2], 0
    mov word [bp - 4], 0
    db 0x33, 0xff ; xor di, di
    mov word [bp - 6], 0
    mov word [bp - 8], 0
    mov word [bp - 10], 0
    mov word [bp - 12], 0
    push ds
    push strict word clear_with_newlines
    call 0:0x3405
    add sp, byte 4

    mov word [bp - 8], 0
    mov word [bp - 10], 0
    mov word [bp - 6], screen_rows
    mov word [bp - 12], screen_columns
    mov word [bp - 2], 0
    jmp short .check_row
.next_row:
    mov word [bp - 4], 0
    jmp short .check_column
.copy_cell:
    load_text_row
    mov ax, [bp - 10]
    shl ax, 1
    db 0x03, 0xd8 ; add bx, ax
    mov ax, [bp - 4]
    shl ax, 1
    db 0x03, 0xd8 ; add bx, ax
    mov al, [di + screen_cells]
    mov [es:bx], al
    inc di

    mov ax, [bp - 10]
    shl ax, 1
    mov dx, [bp - 4]
    shl dx, 1
    db 0x03, 0xc2 ; add ax, dx
    push ax
    load_text_row
    pop ax
    db 0x03, 0xd8 ; add bx, ax
    mov al, [di + screen_cells]
    mov [es:bx + 1], al
    inc di
    inc word [bp - 4]
.check_column:
    mov ax, [bp - 4]
    cmp ax, [bp - 12]
    jl short .copy_cell
    inc word [bp - 2]
.check_row:
    mov ax, [bp - 2]
    cmp ax, [bp - 6]
    jl short .next_row
    call 0:0x1fab
    pop di
    pop si
    leave
    retf
