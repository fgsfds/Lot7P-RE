bits 16
org 0x3b6b

%define copy_path_component 0x3ab2
%define is_dot_component 0x3b0b
%define far_strlen 0x3df3
%define copy_far_string_n 0x3e12


; Split a DOS path into drive, directory, filename, and extension.
split_path:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x58
    push si
    push di
    db 0x33, 0xff ; xor di, di
    mov ax, [bp + 0xa]
    or ax, [bp + 0xc]
    jz short clear_directory
    les bx, word [bp + 0xa]
    mov byte [es:bx], 0x0
clear_directory:
    mov ax, [bp + 0xe]
    or ax, [bp + 0x10]
    jz short clear_basename
    les bx, word [bp + 0xe]
    mov byte [es:bx], 0x0
clear_basename:
    mov ax, [bp + 0x12]
    or ax, [bp + 0x14]
    jz short clear_extension
    les bx, word [bp + 0x12]
    mov byte [es:bx], 0x0
clear_extension:
    mov ax, [bp + 0x16]
    or ax, [bp + 0x18]
    jz short initialize_scratch
    les bx, word [bp + 0x16]
    mov byte [es:bx], 0x0
initialize_scratch:
    lea ax, [bp - 0x58]
    mov word [bp - 0x2], ss
    mov [bp - 0x4], ax
    jmp short check_space
skip_space:
    inc word [bp + 0x6]
check_space:
    les bx, word [bp + 0x6]
    cmp byte [es:bx], 0x20
    jz short skip_space
    push word [bp + 0x8]
    push bx
    nop
    push cs
    call far_strlen
    pop cx
    pop cx
    db 0x8b, 0xf0 ; mov si, ax
    cmp ax, strict word 0x50
    jng short copy_path
    mov si, 0x50
copy_path:
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0x0
    inc word [bp - 0x4]
    push si
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp - 0x2]
    push word [bp - 0x4]
    nop
    push cs
    call copy_far_string_n
    add sp, byte 0xa
    add [bp - 0x4], si
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0x0
    db 0x33, 0xf6 ; xor si, si
scan_backwards:
    dec word [bp - 0x4]
    les bx, word [bp - 0x4]
    mov al, [es:bx]
    cbw
    mov [bp - 0x6], ax
    mov cx, 0x7
    mov bx, character_table
check_character:
    mov ax, [cs:bx]
    cmp ax, [bp - 0x6]
    jz short dispatch_character
    add bx, byte 0x2
    loop check_character
    jmp short scan_backwards
dispatch_character:
    jmp word near [cs:bx + 0xe]
inspect_period:
    db 0x0b, 0xf6 ; or si, si
    jnz short test_extension
    les bx, word [bp - 0x4]
    cmp byte [es:bx + 0x1], 0x0
    jnz short test_extension
    push word [bp - 0x2]
    push bx
    call is_dot_component
    db 0x8b, 0xf0 ; mov si, ax
test_extension:
    db 0x0b, 0xf6 ; or si, si
    jnz short scan_backwards
    test di, 0x2
    jnz short scan_backwards
    or di, byte 0x2
    push word [bp + 0x18]
    push word [bp + 0x16]
    push word [bp - 0x2]
    push word [bp - 0x4]
    mov ax, 0x4
    push ax
    call copy_path_component
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0x0
    jmp short scan_backwards
inspect_drive_separator:
    mov ax, ss
    lea dx, [bp - 0x56]
    cmp ax, [bp - 0x2]
    jnz short scan_backwards
    cmp dx, [bp - 0x4]
    jnz short scan_backwards
inspect_component:
    db 0x0b, 0xf6 ; or si, si
    jz short inspect_basename
    inc word [bp - 0x4]
    les bx, word [bp - 0x4]
    cmp byte [es:bx], 0x0
    jz short save_directory
    or di, byte 0x8
save_directory:
    push word [bp + 0x10]
    push word [bp + 0xe]
    push word [bp - 0x2]
    push word [bp - 0x4]
    mov ax, 0x41
    push ax
    call copy_path_component
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0x0
    dec word [bp - 0x4]
    jmp short inspect_drive
inspect_basename:
    db 0x0b, 0xf6 ; or si, si
    jz short mark_basename
    jmp near scan_backwards
mark_basename:
    inc si
    inc word [bp - 0x4]
    les bx, word [bp - 0x4]
    cmp byte [es:bx], 0x0
    jz short copy_basename
    or di, byte 0x4
copy_basename:
    push word [bp + 0x14]
    push word [bp + 0x12]
    push word [bp - 0x2]
    push word [bp - 0x4]
    mov ax, 0x8
    push ax
    call copy_path_component
    les bx, word [bp - 0x4]
    mov byte [es:bx], 0x0
    dec word [bp - 0x4]
    les bx, word [bp - 0x4]
    cmp byte [es:bx], 0x0
    jz short inspect_drive
    cmp byte [es:bx], 0x3a
    jz short check_drive_position
    jmp near scan_backwards
check_drive_position:
    mov ax, ss
    lea dx, [bp - 0x56]
    cmp ax, [bp - 0x2]
    jz short check_drive_offset
    jmp near scan_backwards
check_drive_offset:
    cmp dx, [bp - 0x4]
    jz short drive_ready
    jmp near scan_backwards
drive_ready:
    jmp short inspect_drive
mark_wildcard:
    db 0x0b, 0xf6 ; or si, si
    jz short set_wildcard_flag
    jmp near scan_backwards
set_wildcard_flag:
    or di, byte 0x1
    jmp near scan_backwards
inspect_drive:
    les bx, word [bp - 0x4]
    cmp byte [es:bx], 0x3a
    jnz short return_split_flags
    cmp byte [bp - 0x57], 0x0
    jz short copy_drive
    or di, byte 0x10
copy_drive:
    push word [bp + 0xc]
    push word [bp + 0xa]
    push ss
    lea ax, [bp - 0x57]
    push ax
    mov ax, 0x2
    push ax
    call copy_path_component
return_split_flags:
    db 0x8b, 0xc7 ; mov ax, di
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

character_table:
    dw 0, '*', '.', '/', ':', '?', 0x5c
    dw inspect_component, mark_wildcard, inspect_period, inspect_basename
    dw inspect_drive_separator, mark_wildcard, inspect_basename

split_path_wrapper:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push word [bp + 0x18]
    push word [bp + 0x16]
    push word [bp + 0x14]
    push word [bp + 0x12]
    push word [bp + 0x10]
    push word [bp + 0xe]
    push word [bp + 0xc]
    push word [bp + 0xa]
    push word [bp + 0x8]
    push word [bp + 0x6]
    push cs
    call split_path
    add sp, byte 0x14
    pop bp
    retf
