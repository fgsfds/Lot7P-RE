bits 16
org 0x5ed

%define run_finalizers 0x157
%define restore_vectors 0x1c0
%define exit_hook 0x16a
%define dos_exit 0x16b
%define exit_count 0x10ba
%define exit_table 0x13da

%macro call_far_in_segment 1
    nop
    push cs
    call %1
%endmacro

; The flags select immediate termination and a return to the caller.
exit_common:
    push bp
    db 0x8b, 0xec ; mov bp, sp
    push si
    mov si, [bp + 8]
    db 0x0b, 0xf6 ; or si, si
    jnz short .restore
    jmp short .check_count
.run_registered:
    dec word [exit_count]
    mov bx, [exit_count]
    mov cl, 2
    shl bx, cl
    call far [bx + exit_table]
.check_count:
    cmp word [exit_count], byte 0
    jnz short .run_registered
    call_far_in_segment run_finalizers
    call far [0x10bc]
.restore:
    call_far_in_segment restore_vectors
    call_far_in_segment exit_hook
    cmp word [bp + 6], byte 0
    jnz short .done
    db 0x0b, 0xf6 ; or si, si
    jnz short .terminate
    call far [0x10c0]
    call far [0x10c4]
.terminate:
    push word [bp + 4]
    call_far_in_segment dos_exit
    pop cx
.done:
    pop si
    pop bp
    ret 6

%macro exit_with_status 1
    push bp
    db 0x8b, 0xec ; mov bp, sp
    %if %1
        mov ax, 1
        push ax
        db 0x33, 0xc0 ; xor ax, ax
    %else
        db 0x33, 0xc0 ; xor ax, ax
        push ax
    %endif
    push ax
    push word [bp + 6]
    call exit_common
    pop bp
    retf
%endmacro

exit_with_status 0
exit_with_status 1

return_after_cleanup:
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    mov ax, 1
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call exit_common
    retf

return_without_cleanup:
    mov ax, 1
    push ax
    push ax
    db 0x33, 0xc0 ; xor ax, ax
    push ax
    call exit_common
    retf
