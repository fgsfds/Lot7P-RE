bits 16
org 0x67f

; Turn a near return address into a far return address.
shift_long_left:
    pop bx
    push cs
    push bx
    cmp cl, 16
    jae short .large_shift
    db 0x8b, 0xd8 ; mov bx, ax
    shl ax, cl
    shl dx, cl
    neg cl
    add cl, 16
    shr bx, cl
    db 0x0b, 0xd3 ; or dx, bx
    retf
.large_shift:
    sub cl, 16
    xchg ax, dx
    db 0x33, 0xc0 ; xor ax, ax
    shl dx, cl
    retf

; DX:AX holds a huge pointer and CX:BX a signed 32-bit displacement.
%macro check_displacement_sign 2
    pop es
    push cs
    push es
    db 0x0b, 0xc9 ; or cx, cx
    jge short %1
    not bx
    not cx
    add bx, byte 1
    adc cx, byte 0
    jmp short %2
%endmacro

%macro normalize_huge_pointer 0
    db 0x8a, 0xe8 ; mov ch, al
    shr ax, cl
    db 0x03, 0xd0 ; add dx, ax
    db 0x8a, 0xc5 ; mov al, ch
    and ax, strict word 15
    retf
%endmacro

huge_add:
    check_displacement_sign add_magnitude, subtract_magnitude
add_magnitude:
    db 0x03, 0xc3 ; add ax, bx
    jnc short .no_carry
    add dx, 0x1000
.no_carry:
    db 0x8a, 0xe9 ; mov ch, cl
    mov cl, 4
    shl ch, cl
    db 0x02, 0xf5 ; add dh, ch
    normalize_huge_pointer

huge_subtract:
    check_displacement_sign subtract_magnitude, add_magnitude
subtract_magnitude:
    db 0x2b, 0xc3 ; sub ax, bx
    jnc short .no_borrow
    sub dx, 0x1000
.no_borrow:
    db 0x8a, 0xf9 ; mov bh, cl
    mov cl, 4
    shl bh, cl
    db 0x32, 0xdb ; xor bl, bl
    db 0x2b, 0xd3 ; sub dx, bx
    normalize_huge_pointer
