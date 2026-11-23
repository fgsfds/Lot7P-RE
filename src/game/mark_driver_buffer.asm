bits 32

; Write the two-byte sentinel at the start of the driver packet.
; Store FF FF without changing the packet pointer held in shared state.
mark_driver_buffer:
    push strict dword 0x24
    call CHECK_STACK
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 8
    xor eax, eax
    mov ax, word [DRIVER_BUFFER_SEGMENT]
    shl eax, 4
    mov word [ebp - 4], ds
    mov dword [ebp - 8], eax
    lgs eax, [ebp - 8]
    mov edx, dword [ebp - 4]
    inc dword [ebp - 8]
    mov word [ebp - 4], dx
    mov byte gs:[eax], 0xff
    lgs eax, [ebp - 8]
    mov byte gs:[eax], 0xff
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
