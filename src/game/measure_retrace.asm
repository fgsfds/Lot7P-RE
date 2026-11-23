bits 32

; Measure vertical-retrace timing with the PIT and VGA status port.
measure_retrace:
.entry:
    push ebx
    push edx
    mov dx, 0x3da
.wait_first_end:
    in al, dx
    test al, 8
    jne short .wait_first_end
.wait_first_start:
    in al, dx
    test al, 8
    je short .wait_first_start
    mov al, 0xd2
    out 0x43, al
    in al, 0x40
    mov ah, al
    in al, 0x40
    xchg al, ah ; preserve the original ModR/M operand order
    and eax, 0xffff
    mov ebx, eax
    mov dx, 0x3da
.wait_second_end:
    in al, dx
    test al, 8
    jne short .wait_second_end
.wait_second_start:
    in al, dx
    test al, 8
    je short .wait_second_start
    mov dx, 0x3da
.wait_third_end:
    in al, dx
    test al, 8
    jne short .wait_third_end
.wait_third_start:
    in al, dx
    test al, 8
    je short .wait_third_start
    mov dx, 0x3da
.wait_fourth_end:
    in al, dx
    test al, 8
    jne short .wait_fourth_end
.wait_fourth_start:
    in al, dx
    test al, 8
    je short .wait_fourth_start
    mov dx, 0x3da
.wait_fifth_end:
    in al, dx
    test al, 8
    jne short .wait_fifth_end
.wait_fifth_start:
    in al, dx
    test al, 8
    je short .wait_fifth_start
    mov al, 0xd2
    out 0x43, al
    in al, 0x40
    mov ah, al
    in al, 0x40
    xchg al, ah ; preserve the original ModR/M operand order
    and eax, 0xffff
    add ebx, 0x10000
    sub ebx, eax
    mov eax, ebx
    and eax, 0xffff
    add eax, 2
    sar eax, 2
    pop edx
    pop ebx
    ret 
