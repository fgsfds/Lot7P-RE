bits 16
org 0

%define data_segment 0x431
%define stack_limit 0x12fc
%define handle_count 0x1258
%define bss_start 0x13da
%define bss_end 0x1514
%define initializer_table 0x13c8
%define finalizer_table 0x13da
%define exit_normal 0x644
%define exit_immediate 0x653
%define psp_segment 0x7b
%define dos_version 0x7d
%define environment_segment 0x77
%define first_free_segment 0x89
%define memory_end 0x91
%define saved_vectors 0x5b

; The load image starts with Borland's real-mode runtime startup.
    mov dx, data_segment
    mov [cs:saved_ds], dx
    mov ah, 0x30
    int 0x21
    mov bp, [2]
    mov bx, [0x2c]
    mov ds, dx
    mov [dos_version], ax
    mov [psp_segment], es
    mov [environment_segment], bx
    mov [memory_end], bp
    call save_vectors
    mov ax, [environment_segment]
    mov es, ax
    db 0x33, 0xc0, 0x8b, 0xd8, 0x8b, 0xf8 ; Borland register encoding
    mov cx, 0x7fff
    cld
.scan_environment:
    repne scasb
    jcxz .memory_error
    inc bx
    cmp [es:di], al
    jne short .scan_environment
    or ch, 0x80
    neg cx
    mov [0x75], cx
    mov cx, 2
    shl bx, cl
    add bx, byte 16
    and bx, byte -16
    mov [0x79], bx

    mov dx, ss
    db 0x2b, 0xea ; sub bp, dx
    mov di, data_segment
    mov es, di
    mov di, [es:stack_limit]
    cmp di, 0x200
    jae short .stack_size_known
    mov di, 0x200
    mov [es:stack_limit], di
.stack_size_known:
    mov cl, 4
    shr di, cl
    inc di
    db 0x3b, 0xef ; cmp bp, di
    jae short .resize_block
.memory_error:
    jmp near out_of_memory
.resize_block:
    db 0x8b, 0xdf, 0x03, 0xda ; mov bx, di / add bx, dx
    mov [first_free_segment], bx
    mov [first_free_segment + 4], bx
    mov ax, [psp_segment]
    db 0x2b, 0xd8 ; sub bx, ax
    mov es, ax
    mov ah, 0x4a
    push di
    int 0x21
    pop di
    shl di, cl
    cli
    mov ss, dx
    db 0x8b, 0xe7 ; mov sp, di
    sti
    mov ax, data_segment
    mov es, ax
    mov [es:stack_limit], di
    db 0x33, 0xc0 ; xor ax, ax
    mov es, [cs:saved_ds]
    mov di, bss_start
    mov cx, bss_end
    db 0x2b, 0xcf ; sub cx, di
    cld
    rep stosb

    cmp word [handle_count], byte 20
    jbe short .start_clock
    cmp byte [dos_version], 3
    jb short .start_clock
    ja short .expand_handles
    cmp byte [dos_version + 1], 30
    jb short .start_clock
.expand_handles:
    mov ax, 0x5801
    mov bx, 2
    int 0x21
    jc short .allocation_failed
    mov ah, 0x67
    mov bx, [handle_count]
    int 0x21
    jc short .allocation_failed
    mov ah, 0x48
    mov bx, 1
    int 0x21
    jc short .allocation_failed
    inc ax
    mov [memory_end], ax
    dec ax
    mov es, ax
    mov ah, 0x49
    int 0x21
    jc short .allocation_failed
    mov ax, 0x5801
    mov bx, 0
    int 0x21
    jnc short .start_clock
.allocation_failed:
    jmp near out_of_memory
.start_clock:
    mov ah, 0
    int 0x1a
    mov [0x81], dx
    mov [0x83], cx
    db 0x0a, 0xc0 ; or al, al
    jz short .initialize
    mov ax, 0x40
    mov es, ax
    mov bx, 0x70
    mov byte [es:bx], 1
.initialize:
    db 0x33, 0xed ; xor bp, bp
    mov es, [cs:saved_ds]
    mov si, initializer_table
    mov di, finalizer_table
    call run_initializers
    %assign argument_word 0x73
    %rep 5
        push word [argument_word]
        %assign argument_word argument_word - 2
    %endrep
    call 0x404:0x22f
    push ax
    nop
    push cs
    call exit_normal

finalize:
    mov es, [cs:saved_ds]
    push si
    push di
    mov si, finalizer_table
    mov di, finalizer_table
    call run_finalizers
    pop di
    pop si
    retf
    retf

dos_exit:
    db 0x8b, 0xec ; mov bp, sp
    mov ah, 0x4c
    mov al, [bp + 4]
    int 0x21

divide_error:
    mov cx, 14
    mov dx, 0x2f
    jmp near fatal_error

save_vectors:
    push ds
    %assign slot saved_vectors
    %rep 4
        %if slot = saved_vectors
            mov ax, 0x3500
        %else
            mov ax, 0x3504 + (slot - saved_vectors) / 4 - 1
        %endif
        int 0x21
        mov [slot], bx
        mov [slot + 2], es
        %assign slot slot + 4
    %endrep
    mov ax, 0x2500
    mov dx, cs
    mov ds, dx
    mov dx, divide_error
    int 0x21
    pop ds
    ret

restore_vectors:
    %assign slot saved_vectors
    %rep 4
        push ds
        %if slot = saved_vectors
            mov ax, 0x2500
        %else
            mov ax, 0x2504 + (slot - saved_vectors) / 4 - 1
        %endif
        lds dx, [slot]
        int 0x21
        pop ds
        %assign slot slot + 4
    %endrep
    retf

; Each callback entry has a state byte, priority, and near or far address.
%macro dispatch_callbacks 1
.restart:
    %if %1
        mov ax, 0x100
    %else
        mov ah, 0
    %endif
    db 0x8b, 0xd7, 0x8b, 0xde ; mov dx, di / mov bx, si
.scan:
    db 0x3b, 0xdf ; cmp bx, di
    je short .found
    cmp byte [es:bx], 0xff
    je short .next
    %if %1
        mov cl, [es:bx + 1]
        db 0x32, 0xed ; xor ch, ch
        db 0x3b, 0xc8 ; cmp cx, ax
        jae short .next
        db 0x8b, 0xc1 ; mov ax, cx
    %else
        cmp [es:bx + 1], ah
        jb short .next
        mov ah, [es:bx + 1]
    %endif
    db 0x8b, 0xd3 ; mov dx, bx
.next:
    add bx, byte 6
    jmp short .scan
.found:
    db 0x3b, 0xd7 ; cmp dx, di
    je short .done
    db 0x8b, 0xda ; mov bx, dx
    cmp byte [es:bx], 0
    mov byte [es:bx], 0xff
    push es
    je short .near_callback
    call far [es:bx + 2]
    pop es
    jmp short .restart
.near_callback:
    call near [es:bx + 2]
    pop es
    jmp short .restart
.done:
    ret
%endmacro

run_initializers:
    dispatch_callbacks 1
run_finalizers:
    dispatch_callbacks 0

write_stderr:
    mov ah, 0x40
    mov bx, 2
    int 0x21
    ret
out_of_memory:
    mov cx, 30
    mov dx, 0x3d
fatal_error:
    mov ds, [cs:saved_ds]
    call write_stderr
    mov ax, 3
    push ax
    nop
    push cs
    call exit_immediate
saved_ds:
    dw 0
