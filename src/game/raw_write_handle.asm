bits 32

; Write raw bytes to a DOS handle, applying append mode and preserving short-write error behavior.
raw_write_handle:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 8
    mov esi, eax
    mov dword [ebp - 8], edx
    mov dword [ebp - 4], ebx
    call GET_HANDLE_FLAGS
    test al, 0x80
    je short .write_bytes
    mov al, 2
    mov bx, si
    xor edx, edx
    mov ah, 0x42
    db 0x8b, 0xca ; mov ecx, edx (original register encoding)
    shr ecx, 0x10
    int 0x21
    rcl dx, 1
    ror dx, 1
    shl edx, 0x10
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (original register encoding)
    mov edi, edx
    test edx, edx
    jge short .write_bytes
    movzx eax, dx
.dos_error:
    call SET_DOS_ERROR
    jmp short .done
.write_bytes:
    mov edx, dword [ebp - 8]
    mov ecx, dword [ebp - 4]
    mov bx, si
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov esi, eax
    mov edi, eax
    mov edx, eax
    test eax, eax
    jge short .check_short_write
    movzx eax, ax
    jmp short .dos_error
.check_short_write:
    cmp eax, dword [ebp - 4]
    je short .result
    call ERRNO_ADDRESS
    mov dword [eax], 0xc
.result:
    mov eax, edx
.done:
    leave
    pop edi
    pop esi
    pop ecx
    ret
