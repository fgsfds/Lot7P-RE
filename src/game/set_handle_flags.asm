bits 32

; Set the initialized flag and store EDX flags for EAX handle.
set_handle_flags:
    push ebx
    or dh, 0x40
    mov ebx, edx
    mov edx, dword [HANDLE_FLAGS_POINTER]
    mov dword [edx + eax*4], ebx
    pop ebx
    ret
