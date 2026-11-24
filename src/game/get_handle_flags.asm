bits 32

; Get handle flags, lazily probing terminal state for the standard handles.
get_handle_flags:
    push ebx
    push edx
    mov edx, eax
    cmp eax, dword [HANDLE_TABLE_COUNT]
    jb short .check_standard_handle
    xor eax, eax
    jmp short .done
.check_standard_handle:
    cmp eax, 5
    jg short .load_flags
    mov ebx, eax
    mov eax, dword [HANDLE_FLAGS_POINTER]
    shl ebx, 2
    test byte [ebx + eax + 1], 0x40
    jne short .load_flags
    or byte [ebx + eax + 1], 0x40
    mov eax, edx
    call IS_TERMINAL
    test eax, eax
    je short .load_flags
    mov eax, dword [HANDLE_FLAGS_POINTER]
    or byte [eax + ebx + 1], 0x20
.load_flags:
    mov eax, dword [HANDLE_FLAGS_POINTER]
    mov eax, dword [eax + edx*4]
.done:
    pop edx
    pop ebx
    ret
