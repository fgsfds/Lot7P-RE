bits 16
org 0x96c

%define get_drive 0x5c4
%define find_first 0x564
%define copy_uppercase 0x944
%define split_path 0x3b6b
%define far_strlen 0x3df3
%define get_environment 0x3186
%define copy_string 0x3dca
%define com_extension 0x12ec
%define exe_extension 0x12f1
%define path_variable 0x12f6
%define drive_buffer 0x14bb
%define basename_buffer 0x146e
%define directory_buffer 0x1478
%define extension_buffer 0x1468
%define path_buffer 0x14bf

%macro call_far_here 1
    nop
    push cs
    call %1
%endmacro

%macro push_data_pointer 1
    push ds
    mov ax, %1
    push ax
%endmacro

%macro push_destination 0
    push word [bp - 2]
    push word [bp - 4]
%endmacro

%macro append_byte 1
    les bx, [bp - 4]
    mov byte [es:bx], %1
    inc word [bp - 4]
%endmacro

get_current_directory:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    push ds
    mov ah, 0x47
    mov dl, [bp + 10]
    lds si, [bp + 6]
    int 0x21
    pop ds
    jc short .done
    db 0x33, 0xc0 ; xor ax, ax
    jmp short .done
.done:
    pop si
    pop bp
    retf 6

; Write an uppercase path, resolving relative directories before testing it.
make_search_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x32
    mov ax, [bp + 24]
    mov dx, [bp + 22]
    mov [bp - 2], ax
    mov [bp - 4], dx
    les bx, [bp + 18]
    cmp byte [es:bx], 0
    jne short .drive_given
    push ss
    lea ax, [bp - 6]
    push ax
    call_far_here get_drive
    pop cx
    pop cx
    jmp short .write_drive
.drive_given:
    les bx, [bp + 18]
    mov al, [es:bx]
    cbw
    and ax, strict word 0x1f
    mov [bp - 6], ax
.write_drive:
    mov al, [bp - 6]
    add al, '@'
    append_byte al
    append_byte ':'
    les bx, [bp + 14]
    cmp byte [es:bx], 0x5c
    je short .copy_directory
    cmp byte [es:bx], '/'
    je short .copy_directory
    append_byte 0x5c
    push word [bp - 6]
    push_destination
    push cs
    call get_current_directory
    db 0x0b, 0xc0 ; or ax, ax
    jz short .check_directory_length
    mov ax, 3
    jmp near .done
.check_directory_length:
    push_destination
    call_far_here far_strlen
    pop cx
    pop cx
    db 0x8b, 0xd0, 0x0b, 0xd2 ; mov dx, ax / or dx, dx
    jz short .copy_directory
    add [bp - 4], dx
    append_byte 0x5c
.copy_directory:
    push_destination
    push word [bp + 16]
    push word [bp + 14]
    call copy_uppercase
    mov [bp - 2], dx
    mov [bp - 4], ax
    les bx, [bp - 4]
    cmp byte [es:bx - 1], 0x5c
    je short .copy_basename
    cmp byte [es:bx - 1], '/'
    je short .copy_basename
    mov byte [es:bx], 0x5c
    inc word [bp - 4]
.copy_basename:
    push_destination
    push word [bp + 12]
    push word [bp + 10]
    call copy_uppercase
    mov [bp - 2], dx
    mov [bp - 4], ax
    mov ax, [bp + 6]
    or ax, [bp + 8]
    jz short .probe
    push dx
    push word [bp - 4]
    push word [bp + 8]
    push word [bp + 6]
    call copy_uppercase
.probe:
    push ss
    lea ax, [bp - 0x32]
    push ax
    test word [bp + 4], 2
    jz short .include_directories
    mov ax, 0x27
    jmp short .search
.include_directories:
    mov ax, 0x37
.search:
    push ax
    push word [bp + 24]
    push word [bp + 22]
    call_far_here find_first
    add sp, byte 10
.done:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 22

%macro try_extension 1
    push_destination
    push_data_pointer drive_buffer
    push_data_pointer directory_buffer
    push_data_pointer basename_buffer
    push_data_pointer %1
    push word [bp + 8]
    call make_search_path
%endmacro

; Search the initial directory and the semicolon-delimited path list.
search_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 8
    push si
    push di
    mov [bp - 2], ds
    mov word [bp - 4], path_buffer
    mov word [bp - 6], 0
    mov word [bp - 8], 0
    db 0x33, 0xff ; xor di, di
    mov ax, [bp + 10]
    or ax, [bp + 12]
    jnz short .split
    les bx, [bp + 10]
    cmp byte [es:bx], 0
    jz short .check_flags
.split:
    push_data_pointer extension_buffer
    push_data_pointer basename_buffer
    push_data_pointer directory_buffer
    push_data_pointer drive_buffer
    push word [bp + 12]
    push word [bp + 10]
    call_far_here split_path
    add sp, byte 20
    db 0x8b, 0xf8 ; mov di, ax
.check_flags:
    db 0x8b, 0xc7 ; mov ax, di
    and ax, strict word 5
    cmp ax, strict word 4
    je short .search_flags
    db 0x33, 0xd2, 0x33, 0xc0 ; clear DX:AX
    jmp near .done
.search_flags:
    test word [bp + 8], 2
    jz short .select_path_list
    test di, 8
    jz short .check_extension
    and word [bp + 8], byte -2
.check_extension:
    test di, 2
    jz short .select_path_list
    and word [bp + 8], byte -3
.select_path_list:
    test word [bp + 8], 1
    jz short .check_list_pointer
    push word [bp + 6]
    push word [bp + 4]
    call_far_here get_environment
    pop cx
    pop cx
    mov [bp - 6], dx
    mov [bp - 8], ax
    jmp short .try_path
.check_list_pointer:
    test word [bp + 8], 4
    jz short .try_path
    mov ax, [bp + 6]
    mov dx, [bp + 4]
    mov [bp - 6], ax
    mov [bp - 8], dx
.try_path:
    try_extension extension_buffer
    db 0x8b, 0xd0, 0x0b, 0xc0 ; mov dx, ax / or ax, ax
    jnz short .check_retry
    jmp near .result
.check_retry:
    cmp dx, byte 3
    je short .next_directory
    test word [bp + 8], 2
    jz short .next_directory
    try_extension com_extension
    db 0x8b, 0xd0, 0x0b, 0xc0 ; mov dx, ax / or ax, ax
    jnz short .check_retry_again
    jmp near .result
.check_retry_again:
    cmp dx, byte 3
    je short .next_directory
    try_extension exe_extension
    db 0x0b, 0xc0 ; or ax, ax
    jnz short .next_directory
    jmp near .result
.next_directory:
    mov ax, [bp - 8]
    or ax, [bp - 6]
    jz short .missing
    les bx, [bp - 8]
    cmp byte [es:bx], 0
    jnz short .parse_drive
.missing:
    mov word [bp - 2], 0
    mov word [bp - 4], 0
    jmp short .result
.parse_drive:
    db 0x33, 0xff ; xor di, di
    les bx, [bp - 8]
    cmp byte [es:bx + 1], ':'
    jne short .terminate_drive
    mov al, [es:bx]
    mov [di + drive_buffer], al
    inc word [bp - 8]
    inc di
    les bx, [bp - 8]
    mov al, [es:bx]
    mov [di + drive_buffer], al
    inc word [bp - 8]
    inc di
.terminate_drive:
    mov byte [di + drive_buffer], 0
    db 0x33, 0xff ; xor di, di
    jmp short .copy_directory
.check_delimiter:
    cmp byte [di + directory_buffer], ';'
    jne short .advance
    mov byte [di + directory_buffer], 0
    inc word [bp - 8]
    jmp short .check_directory
.advance:
    inc di
.copy_directory:
    les bx, [bp - 8]
    inc word [bp - 8]
    mov al, [es:bx]
    mov [di + directory_buffer], al
    db 0x0a, 0xc0 ; or al, al
    jnz short .check_delimiter
.check_directory:
    dec word [bp - 8]
    cmp byte [directory_buffer], 0
    je short .root
    jmp near .try_path
.root:
    mov byte [directory_buffer], 0x5c
    mov byte [directory_buffer + 1], 0
    jmp near .try_path
.result:
    mov dx, [bp - 2]
    mov ax, [bp - 4]
.done:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret 10

search_executable_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push word [bp + 8]
    push word [bp + 6]
    push word [bp + 4]
    push_data_pointer path_variable
    call search_path
    pop bp
    ret 6

%macro search_into_buffer 1
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 4
    push word [bp + 8]
    push word [bp + 6]
    mov ax, %1
    push ax
    push word [bp + 12]
    push word [bp + 10]
    call search_path
    mov [bp - 2], dx
    mov [bp - 4], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short %%copy
    les bx, [bp + 14]
    mov byte [es:bx], 0
    jmp short %%done
%%copy:
    push_destination
    push word [bp + 16]
    push word [bp + 14]
    call_far_here copy_string
    add sp, byte 8
%%done:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
%endmacro

search_environment_into_buffer:
    search_into_buffer 1
search_list_into_buffer:
    search_into_buffer 4
