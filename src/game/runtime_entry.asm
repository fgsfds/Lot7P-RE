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
    jmp short .read_psp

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
    jmp short .read_psp
.default_selectors:
    mov edx, ds
    mov cx, 0x24
    mov ds, ecx
    mov cx, [0x2c]
    mov ds, edx
    mov bx, 0x17
    mov al, 0

.read_psp:
    mov [STACK_BASE + 34], al
    mov es, ebx
    mov [es:ENTRY_OFFSET + 0x74], ds
    mov [STACK_BASE + 36], esi
    mov [STACK_BASE + 40], cx
    push esi
    mov es, [STACK_BASE]
    mov edx, BSS_END
    add edx, byte 15
    and dl, 0xf0
    db 0x2b, 0xc9       ; sub ecx, ecx
    mov cl, [es:edi - 1]
    cld
    mov al, ' '
    repe scasb
    lea esi, [edi - 1]
    db 0x8b, 0xfa       ; mov edi, edx
    mov ebx, es
    mov edx, ds
    mov ds, ebx
    mov es, edx
    jz near .end_command_tail
    inc ecx
    rep movsb
.end_command_tail:
    db 0x2a, 0xc0       ; sub al, al
    stosb
    stosb
    pop esi
    dec edi
    push edi
    push edx
    mov ds, [es:STACK_BASE + 40]
    db 0x2b, 0xed       ; sub ebp, ebp

.scan_environment:
    mov eax, [esi]
    or eax, 0x20202020
    cmp eax, 'no87'
    jne short .skip_variable
    cmp byte [esi + 4], '='
    jne short .skip_variable
    inc ebp
.skip_variable:
    cmp byte [esi], 0
    lodsb
    jne short .skip_variable
    cmp byte [esi], 0
    jne short .scan_environment
    lodsb
    inc esi
    inc esi
.copy_program_name:
    cmp byte [esi], 0
    movsb
    jne short .copy_program_name
    pop ds
    pop esi
    db 0x8b, 0xdc       ; mov ebx, esp
    mov [STACK_BASE + 32], bp
    mov [STACK_BASE + 4], edi
    mov [STACK_BASE - 16], ebx

    mov ecx, BSS_END
    mov edi, BSS_START
    db 0x2b, 0xcf       ; sub ecx, edi
    db 0x8a, 0xd1       ; mov dl, cl
    shr ecx, 2
    db 0x2b, 0xc0       ; sub eax, eax
    rep stosd
    db 0x8a, 0xca       ; mov cl, dl
    and cl, 3
    rep stosb
    mov eax, BSS_END
    add eax, strict dword 15
    and al, 0xf0
    mov [STACK_BASE - 8], eax
    mov [STACK_BASE - 4], esi

    call INIT_OFFSET
    db 0x2b, 0xed       ; sub ebp, ebp
    call MAIN_WRAPPER
    jmp short .exit

    ; Runtime diagnostic path writes to the embedded "con" device name.
    push edx
    push eax
    mov edx, ENTRY_OFFSET + 0x76
    mov ax, 0x3d01
    int 0x21
    db 0x66, 0x8b, 0xd8 ; mov bx, ax
    pop edx
    db 0x8b, 0xf2       ; mov esi, edx
    cld
.length:
    lodsb
    cmp al, 0
    jne short .length
    db 0x8b, 0xce       ; mov ecx, esi
    db 0x2b, 0xca       ; sub ecx, edx
    dec ecx
    mov ah, 0x40
    int 0x21
    pop eax
.exit:
    push eax
    call FINI_OFFSET
    pop eax
    mov ah, 0x4c
    int 0x21
    times 3 nop

    mov ds, [cs:ENTRY_OFFSET + 0x74]
    ret

.restore_far_context:
    db 0x8b, 0xc8, 0x8b, 0xc2, 0x8b, 0xe5 ; mov ecx, eax / mov eax, edx / mov esp, ebp
    xchg [ebp + 0x28], ecx
    xchg [ebp + 0x2c], eax
    pop gs
    pop fs
    pop es
    pop ds
    pop edi
    pop esi
    pop ebp
    pop ebx
    pop ebx
    pop edx
    retf

    cli
    ret

.set_interrupt_vector:
    push edx
    mov edx, ebx
    cmp byte [STACK_BASE + 34], 2
    jb short .normal_vector
    cmp byte [STACK_BASE + 34], 8
    ja short .normal_vector
    push ds
    mov ds, ecx
    mov cl, al
    mov al, 4
    mov ah, 0x25
    int 0x21
    pop ds
    jmp short .vector_done
.normal_vector:
    push ds
    mov ds, ecx
    mov ah, 0x25
    int 0x21
    pop ds
.vector_done:
    pop edx
    ret

    sti
    ret

    push ebp
    mov ebp, esp
    lea eax, [ebp + 0x10]
    add eax, byte 4
    mov eax, [eax - 4]
    push eax
    push byte 0
    push dword [ebp + 0xc]
    push dword [ebp + 8]
    call 0x2d1
    add esp, byte 16
    pop ebp
    ret
