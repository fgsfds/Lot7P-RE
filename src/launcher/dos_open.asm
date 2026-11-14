bits 16
org 0x3247

%define set_errno 0x700
%define ioctl_handle 0x20b5
%define file_attributes 0x27ad
%define dos_close 0x27f2
%define create_file 0x321a
%define truncate_at_position 0x3235

%define handle_flags 0x125a
%define default_open_mode 0x1282
%define create_mask 0x1284
%define dos_errno 0x1286

; Implement create, truncate and open flags and register the DOS handle.
open_dos_file:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x4
    push si
    push di
    mov si, [bp + 0xa]
    mov di, [bp + 0xc]
    test si, 0xc000
    jnz short read_attributes
    mov ax, [default_open_mode]
    and ax, strict word 0xc000
    db 0x0b, 0xf0 ; or si, ax
read_attributes:
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call file_attributes
    add sp, byte 0x6
    mov [bp - 0x2], ax
    test si, 0x100
    jnz short check_create_permissions
    jmp near open_existing_file
check_create_permissions:
    and di, [create_mask]
    db 0x8b, 0xc7 ; mov ax, di
    test ax, 0x180
    jnz short check_file_exists
    mov ax, 0x1
    push ax
    call set_errno
check_file_exists:
    cmp word [bp - 0x2], -1
    jnz short reject_existing_file
    cmp word [dos_errno], 0x2
    jz short choose_create_attributes
    push word [dos_errno]
report_open_error:
    call set_errno
    jmp near restore_open_frame
choose_create_attributes:
    test di, 0x80
    jz short readonly_create
    db 0x33, 0xc0 ; xor ax, ax
    jmp short save_create_attributes
readonly_create:
    mov ax, 0x1
save_create_attributes:
    mov [bp - 0x2], ax
    jmp short create_missing_file
reject_existing_file:
    test si, 0x400
    jz short open_existing_file
    mov ax, 0x50
    push ax
    jmp short report_open_error
create_missing_file:
    test si, 0xf0
    jz short create_with_attributes
    push word [bp + 0x8]
    push word [bp + 0x6]
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call create_file
    db 0x8b, 0xf8 ; mov di, ax
    db 0x0b, 0xc0 ; or ax, ax
    jnl short close_created_handle
    jmp near return_handle
close_created_handle:
    push di
    nop
    push cs
    call dos_close
    pop cx
    jmp short open_existing_file
create_with_attributes:
    push word [bp + 0x8]
    push word [bp + 0x6]
    push word [bp - 0x2]
    call create_file
    db 0x8b, 0xf8 ; mov di, ax
    db 0x0b, 0xc0 ; or ax, ax
    jnl short record_handle_flags
    jmp near return_handle
open_existing_file:
    push si
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call dos_open
    add sp, byte 0x6
    db 0x8b, 0xf8 ; mov di, ax
    db 0x0b, 0xc0 ; or ax, ax
    jl short record_handle_flags
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    push di
    nop
    push cs
    call ioctl_handle
    pop cx
    pop cx
    mov [bp - 0x4], ax
    test ax, 0x80
    jz short check_truncate
    or si, strict word 0x2000
    test si, 0x8000
    jz short update_attributes
    and ax, strict word 0xff
    or ax, strict word 0x20
    db 0x33, 0xd2 ; xor dx, dx
    push dx
    push ax
    mov ax, 0x1
    push ax
    push di
    nop
    push cs
    call ioctl_handle
    add sp, byte 0x8
    jmp short update_attributes
check_truncate:
    test si, 0x200
    jz short update_attributes
    push di
    call truncate_at_position
update_attributes:
    test word [bp - 0x2], 0x1
    jz short record_handle_flags
    test si, 0x100
    jz short record_handle_flags
    test si, 0xf0
    jz short record_handle_flags
    mov ax, 0x1
    push ax
    push ax
    push word [bp + 0x8]
    push word [bp + 0x6]
    nop
    push cs
    call file_attributes
    add sp, byte 0x8
record_handle_flags:
    db 0x0b, 0xff ; or di, di
    jl short return_handle
    test si, 0x300
    jz short no_create_flags
    mov ax, 0x1000
    jmp short combine_open_flags
no_create_flags:
    db 0x33, 0xc0 ; xor ax, ax
combine_open_flags:
    db 0x8b, 0xd6 ; mov dx, si
    and dx, strict word 0xf8ff
    db 0x0b, 0xd0 ; or dx, ax
    push dx
    test word [bp - 0x2], 0x1
    jz short set_writable_flag
    db 0x33, 0xc0 ; xor ax, ax
    jmp short store_open_flags
set_writable_flag:
    mov ax, 0x100
store_open_flags:
    pop dx
    db 0x0b, 0xd0 ; or dx, ax
    db 0x8b, 0xdf ; mov bx, di
    shl bx, 1
    mov [bx + handle_flags], dx
return_handle:
    db 0x8b, 0xc7 ; mov ax, di
restore_open_frame:
    pop di
    pop si
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf

; Translate access and share flags to the DOS open interrupt.
dos_open:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, byte 0x2
    mov al, 0x1
    mov cx, [bp + 0xa]
    test cx, 0x2
    jnz short apply_share_mode
    mov al, 0x2
    test cx, 0x4
    jnz short apply_share_mode
    mov al, 0x0
apply_share_mode:
    push ds
    lds dx, word [bp + 0x6]
    mov cl, 0xf0
    and cl, [bp + 0xa]
    db 0x0a, 0xc1 ; or al, cl
    mov ah, 0x3d
    int byte 0x21
    pop ds
    jc short dos_open_error
    mov [bp - 0x2], ax
    mov ax, [bp + 0xa]
    and ax, strict word 0xb8ff
    or ax, strict word 0x8000
    mov bx, [bp - 0x2]
    shl bx, 1
    mov [bx + handle_flags], ax
    mov ax, [bp - 0x2]
    jmp short return_dos_open
dos_open_error:
    push ax
    call set_errno
return_dos_open:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    retf
