bits 32

; Delete EAX path through DOS function 41h and translate carry errors.
delete_file:
    push edx
    mov edx, eax
    mov ah, 0x41
    int 0x21
    rcl eax, 1
    ror eax, 1
    test eax, eax
    jge short .branch_19
    movzx eax, ax
    call FUNCTION_2E97F
    jmp short .branch_1b
.branch_19:
    xor eax, eax
.branch_1b:
    pop edx
    ret
