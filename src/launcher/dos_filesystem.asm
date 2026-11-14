bits 16
org 0x527

%define dos_error 0x739

%macro begin_far 0
    push bp
    db 0x8b, 0xec ; mov bp, sp
%endmacro

get_attributes:
    begin_far
    push ds
    mov ah, 0x43
    db 0x32, 0xc0 ; xor al, al
    lds dx, [bp + 6]
    int 0x21
    pop ds
    jc short .failed
    les bx, [bp + 10]
    mov [es:bx], cx
    db 0x33, 0xc0
    jmp short .done
.failed:
    push ax
    call dos_error
.done:
    pop bp
    retf

set_attributes:
    begin_far
    push ds
    mov ah, 0x43
    mov al, 1
    lds dx, [bp + 6]
    mov cx, [bp + 10]
    int 0x21
    pop ds
    jc short .failed
    db 0x33, 0xc0
    jmp short .done
.failed:
    push ax
    call dos_error
.done:
    pop bp
    retf

%macro find_directory_entry 1
    begin_far
    push ds
    mov ah, 0x2f
    int 0x21
    push es
    push bx
    mov ah, 0x1a
    %if %1
        lds dx, [bp + 12]
    %else
        lds dx, [bp + 6]
    %endif
    int 0x21
    %if %1
        mov ah, 0x4e
        mov cx, [bp + 10]
        lds dx, [bp + 6]
    %else
        mov ah, 0x4f
    %endif
    int 0x21
    pushf
    pop cx
    xchg ax, bx
    mov ah, 0x1a
    pop dx
    pop ds
    int 0x21
    push cx
    popf
    pop ds
    jc short %%failed
    db 0x33, 0xc0
    jmp short %%done
%%failed:
    push bx
    call dos_error
%%done:
    pop bp
    retf
%endmacro

find_first:
    find_directory_entry 1
find_next:
    find_directory_entry 0

get_current_drive:
    begin_far
    mov ah, 0x19
    int 0x21
    mov ah, 0
    inc ax
    les bx, [bp + 6]
    mov [es:bx], ax
    pop bp
    retf

select_drive:
    begin_far
    mov dl, [bp + 6]
    dec dl
    mov ah, 0x0e
    int 0x21
    mov ah, 0
    les bx, [bp + 8]
    mov [es:bx], ax
    pop bp
    retf
    retf
