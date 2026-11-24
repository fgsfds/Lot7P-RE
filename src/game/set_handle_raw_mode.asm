bits 32

; Set runtime binary mode and enable raw device input with DOS IOCTL when applicable.
set_handle_raw_mode:
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov esi, eax
    call GET_HANDLE_FLAGS
    or al, 0x40
    mov ebx, eax
    mov eax, esi
    mov edx, ebx
    call SET_HANDLE_FLAGS
    test bh, 0x20
    je short .success
    mov bx, si
    mov al, 0
    mov ah, 0x44
    int 0x21
    rcl edx, 1
    ror edx, 1
    mov dword [ebp - 4], edx
    test edx, edx
    jge short .set_device_mode
.dos_error:
    movzx eax, word [ebp - 4]
    call SET_DOS_ERROR
    jmp short .done
.set_device_mode:
    mov dl, byte [ebp - 4]
    mov bx, si
    or dl, 0x20
    xor dh, dh
    mov al, 1
    mov ah, 0x44
    int 0x21
    rcl edx, 1
    ror edx, 1
    mov dword [ebp - 4], edx
    test edx, edx
    jl short .dos_error
.success:
    xor eax, eax
.done:
    leave
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
