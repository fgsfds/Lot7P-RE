bits 32

; Seek EAX handle by EDX displacement with EBX origin; translate DOS carry errors.
seek_handle:
    push ecx
    mov ecx, ebx
    mov bx, ax
    mov al, cl
    mov ah, 0x42
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    shr ecx, 0x10
    int 0x21
    rcl dx, 1
    ror dx, 1
    shl edx, 0x10
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (load-form encoding)
    mov eax, edx
    test edx, edx
    jge short .done
    movzx eax, dx
    call SET_DOS_ERROR
    mov eax, 0xffffffff
.done:
    pop ecx
    ret
