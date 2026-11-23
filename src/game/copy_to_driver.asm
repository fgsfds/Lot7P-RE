bits 32

; Copy a caller buffer to the conventional-memory driver packet.
; EAX: source pointer, EDX: byte count. GS receives DS to access the segment-shifted linear address.
copy_to_driver:
    push strict dword 0x28
    call CHECK_STACK
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x10
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], edx
    xor eax, eax
    mov ax, word [DRIVER_BUFFER_SEGMENT]
    shl eax, 4
    mov word [ebp - 0xc], ds
    mov dword [ebp - 0x10], eax
.copy_byte:
    mov eax, dword [ebp - 4]
    dec dword [ebp - 4]
    test eax, eax
    je short .return
    mov edx, dword [ebp - 8]
    inc dword [ebp - 8]
    lgs eax, [ebp - 0x10]
    mov ebx, dword [ebp - 0xc]
    inc dword [ebp - 0x10]
    mov word [ebp - 0xc], bx
    mov dl, byte [edx]
    mov byte gs:[eax], dl
    jmp short .copy_byte
.return:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
