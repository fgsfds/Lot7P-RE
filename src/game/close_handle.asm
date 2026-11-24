bits 32

; Close EAX DOS handle and clear runtime flags on success.
close_handle:
    push ebx
    push edx
    mov edx, eax
    mov bx, ax
    mov ah, 0x3e
    int 0x21
    rcl eax, 1
    ror eax, 1
    test eax, eax
    jl short .invalid_handle
    mov eax, edx
    xor edx, edx
    call SET_HANDLE_FLAGS
    xor eax, eax
    jmp short .done
.invalid_handle:
    call ERRNO_ADDRESS
    mov dword [eax], 4
    mov eax, 0xffffffff
.done:
    pop edx
    pop ebx
    ret
