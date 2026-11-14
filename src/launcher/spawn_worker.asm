bits 16
org 0x20f0

%define build_command_tail 0x2c2
%define build_environment 0x3c5
%define search_executable_path 0xc71
%define release_memory 0x1b79
%define environment_vector 0x13b6
%define flush_hook 0x10bc
%define errno 0x7f

; Resolve the child path, build DOS process arguments, and dispatch the selected exec routine.
spawn_worker:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    sub sp, 0xe
    push word [bp + 0x8]
    push word [bp + 0x6]
    mov ax, [bp + 0x12]
    or ax, strict word 2
    push ax
    call search_executable_path
    mov [bp + 0x8], dx
    mov [bp + 0x6], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short allocate_command_tail
    mov word [errno], 0x2
spawn_error:
    mov ax, 0xffff
    jmp near return_spawn
allocate_command_tail:
    push word [bp + 0xc]
    push word [bp + 0xa]
    call build_command_tail
    mov [bp - 0x2], dx
    mov [bp - 0x4], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short choose_environment
    mov word [errno], 0x8
    jmp short spawn_error
choose_environment:
    mov ax, [bp + 0xe]
    or ax, [bp + 0x10]
    jnz short allocate_environment
    mov ax, [environment_vector + 2]
    mov dx, [environment_vector]
    mov [bp + 0x10], ax
    mov [bp + 0xe], dx
allocate_environment:
    push word [bp + 0x10]
    push word [bp + 0xe]
    push word [bp + 0x8]
    push word [bp + 0x6]
    push ss
    lea ax, [bp - 0xc]
    push ax
    call build_environment
    mov [bp - 0x6], dx
    mov [bp - 0x8], ax
    db 0x0b, 0xc2 ; or ax, dx
    jnz short execute_child
    mov word [errno], 0x8
    push word [bp - 0x2]
    push word [bp - 0x4]
    nop
    push cs
    call release_memory
    pop cx
    pop cx
    jmp short spawn_error
execute_child:
    call word far [flush_hook]
    push word [bp - 0x6]
    push word [bp - 0x8]
    push word [bp - 0x2]
    push word [bp - 0x4]
    push word [bp + 0x8]
    push word [bp + 0x6]
    call word near [bp + 0x4]
    add sp, 0xc
    mov [bp - 0xe], ax
    push word [bp - 0xa]
    push word [bp - 0xc]
    nop
    push cs
    call release_memory
    pop cx
    pop cx
    push word [bp - 0x2]
    push word [bp - 0x4]
    nop
    push cs
    call release_memory
    pop cx
    pop cx
    mov ax, [bp - 0xe]
return_spawn:
    db 0x8b, 0xe5 ; mov sp, bp
    pop bp
    ret
