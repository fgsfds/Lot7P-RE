bits 32

; Query the current DOS file position and translate carry errors.
tell_handle:
    push ebx
    push ecx
    push edx
    mov bx, ax
    xor edx, edx
    mov al, 1
    mov ah, 0x42
    db 0x8b, 0xca ; mov ecx, edx (original register encoding)
    shr ecx, 0x10
    int 0x21
    rcl dx, 1
    ror dx, 1
    shl edx, 0x10
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (original register encoding)
    mov eax, edx
    test edx, edx
    jge short .normalize_position
    movzx eax, dx
    call SET_DOS_ERROR
    mov eax, 0xffffffff
    jmp short .done
.normalize_position:
    xor eax, strict dword 0xc0000000
    add eax, strict dword 0x40000000
.done:
    pop edx
    pop ecx
    pop ebx
    ret
