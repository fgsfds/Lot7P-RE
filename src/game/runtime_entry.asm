bits 32

    jmp short startup
    db 'WATCOM C/C++32 Run-Time system. (c) Copyright by WATCOM International Corp. 1988-1993. All rights reserved.'
    times 3 db 0x90
    dw 3, 0, 0
    db 'con', 0

startup:
    sti
    and esp, byte -4
    db 0x8b, 0xdc       ; mov ebx, esp

; The four link layouts differ in the addresses of these runtime globals.
%define initial_stack (STACK_BASE + 8)
%define saved_stack (STACK_BASE - 12)
%define dos_major (STACK_BASE + 42)
%define dos_minor (dos_major + 1)

    mov [initial_stack], ebx
    mov [saved_stack], ebx
    mov ax, 0x24
    mov [STACK_BASE], ax
    mov ebx, 0x50484152
    db 0x2b, 0xc0       ; sub eax, eax
    mov ah, 0x30
    int 0x21
    mov [dos_major], al
    mov [dos_minor], ah
    db 0x8b, 0xc8       ; mov ecx, eax
    db 0x2b, 0xf6       ; sub esi, esi
    mov edi, 0x81
    shr eax, 16
    cmp ax, strict word 0x4458
    jne near .check_4243
    sub bl, 0x30
    db 0x8a, 0xc3       ; mov al, bl
    db 0x8c, 0xdb       ; mov ebx, ds
    mov cx, 0x2c
    jmp short .selected

.check_4243:
    cmp ax, strict word 0x4243
    jne near .query_extender
    mov [ENV_BLOCK], edx
    db 0x8b, 0xf2       ; mov esi, edx
    mov edx, [esi + 0x1c]
    db 0x8b, 0xdc       ; mov ebx, esp
    db 0x2b, 0xda       ; sub ebx, edx
    mov ah, 0x4a
    int 0x21
    db 0x8c, 0xdb       ; mov ebx, ds
    mov [STACK_BASE], ds
    mov eax, [esi + 0x10]
    db 0x03, 0xf8       ; add edi, eax
    db 0x2b, 0xf6       ; sub esi, esi
    mov si, [eax + 0x2c]
    shl esi, 4
    mov ecx, ds
    mov al, 9
.selected:
    jmp short 0x14f

.query_extender:
    mov dx, 0x78
    mov ax, 0xff00
    int 0x21
    cmp al, 0
    je short .default_selectors
    mov eax, gs
    cmp ax, strict word 0
    je short .save_selectors
    mov [ENV_BLOCK + 4], ax
.save_selectors:
    mov al, 1
    db 0x8c, 0xdb       ; mov ebx, ds
    mov [STACK_BASE], es
    db 0x66, 0x26, 0x8b, 0x0d
    dd 0x2c            ; mov cx, [es:0x2c] with original prefix order
    jmp short 0x14f
.default_selectors:
    mov edx, ds
    mov cx, 0x24
    mov ds, ecx
    mov cx, [0x2c]
    mov ds, edx
    mov bx, 0x17
    mov al, 0
