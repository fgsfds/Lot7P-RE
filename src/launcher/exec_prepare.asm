bits 16
org 0x25cc

%define out_of_memory 0x27a
%define set_errno 0x700
%define allocate 0x1c83
%define environment_segment 0x77
%define environment_capacity 0x79
%define psp_segment 0x7b
%define environment_vector 0x13b6
resize_dos_block:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    mov ah, 0x4a
    mov bx, [bp + 0x8]
    mov es, word [bp + 0x6]
    int byte 0x21
    jc short resize_failed
    mov ax, 0xffff
    jmp short return_resize
resize_failed:
    push bx
    push ax
    call set_errno
    pop ax
return_resize:
    pop bp
    retf

; Build the runtime far-pointer vector from the PSP environment.
initialize_environment:
    push si
    push di
    mov es, word [environment_segment]
    db 0x33, 0xff ; xor di, di
    push es
    push word [environment_capacity]
    nop
    push cs
    call allocate
    pop bx
    db 0x8b, 0xd8 ; mov bx, ax
    pop es
    mov [environment_vector], ax
    mov [environment_vector + 2], dx
    push ds
    mov ds, dx
    db 0x0b, 0xc2 ; or ax, dx
    jnz short build_environment_vector
    nop
    nop
    jmp near out_of_memory
build_environment_vector:
    db 0x33, 0xc0 ; xor ax, ax
    mov cx, 0xffff
    cmp byte [es:di], 0x0
    jz short terminate_environment
save_environment_entry:
    mov [bx], di
    mov word [bx + 0x2], es
    add bx, 0x4
    repne scasb
    cmp [es:di], al
    jnz short save_environment_entry
terminate_environment:
    mov [bx], ax
    mov [bx + 0x2], ax
    pop ds
    pop di
    pop si
    mov ax, [environment_vector + 2]
    mov [0x73], ax
    mov ax, [environment_vector]
    mov [0x71], ax
    ret

saved_stack_pointer: dw 0
saved_stack_segment: dw 0

; Prepare the DOS EXEC parameter block and copy the path into the PSP.
prepare_child_exec:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0x2e
    push si
    push ds
    push di
    push es
    push ss
    pop es
    mov ax, [bp + 0xc]
    mov dx, [bp + 0xe]
    mov cl, 0x4
    shr ax, cl
    db 0x03, 0xc2 ; add ax, dx
    mov [bp - 0xe], ax
    push ds
    lds si, word [bp + 0x8]
    mov [bp - 0xc], si
    mov word [bp - 0xa], ds
    mov ax, 0x2901
    lea di, [bp - 0x2e]
    mov [bp - 0x8], di
    mov word [bp - 0x6], es
    inc si
    int byte 0x21
scan_command_tail:
    mov al, [si]
    cmp al, 0x20
    jz short parse_second_fcb
    cmp al, 0x9
    jz short parse_second_fcb
    cmp al, 0xd
    jz short parse_second_fcb
    inc si
    jmp short scan_command_tail
parse_second_fcb:
    mov ax, 0x2901
    lea di, [bp - 0x1e]
    mov [bp - 0x4], di
    mov word [bp - 0x2], es
    int byte 0x21
    pop ds
    push ds
    push es
    mov es, word [psp_segment]
    lds si, word [bp + 0x4]
    mov di, 0x80
    mov cx, 0x7f
    cld
copy_child_path:
    lodsb
    test al, al
    jz short terminate_child_path
    stosb
    loop copy_child_path
    mov al, 0x0
terminate_child_path:
    stosb
    pop es
    pop ds
