bits 32

; Read a byte through the scanner cursor or mark end of input.
scan_string_read_byte:
    push edx
    mov edx, dword [eax + 8]
    movzx edx, byte [edx]
    test edx, edx
    je short .branch_10
    inc dword [eax + 8]
    jmp short .branch_19
.branch_10:
    mov edx, 0xffffffff
    or byte [eax + 0x10], 2
.branch_19:
    mov eax, edx
    pop edx
    ret
