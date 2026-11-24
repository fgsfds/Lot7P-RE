bits 32

; Choose stream buffer size and allocate, falling back to the embedded one-byte buffer.
allocate_stream_buffer:
    push edx
    mov edx, eax
    call INITIALIZE_STREAM_MODE
    cmp dword [edx + 0x14], 0
    jne short .requested_size
    test byte [edx + 0xd], 2
    je short .check_unbuffered
    mov dword [edx + 0x14], 0x86
    jmp short .requested_size
.check_unbuffered:
    test byte [edx + 0xd], 4
    je short .allocate
    mov dword [edx + 0x14], 1
    jmp short .requested_size
.allocate:
    mov dword [edx + 0x14], 0x1000
.requested_size:
    mov eax, dword [edx + 0x14]
    call ALLOCATE_MEMORY
    mov dword [edx + 8], eax
    test eax, eax
    jne short .owned_buffer
    and byte [edx + 0xd], 0xf8
    lea eax, [edx + 0x18]
    or byte [edx + 0xd], 4
    mov dword [edx + 8], eax
    mov dword [edx + 0x14], 1
    jmp short .initialize_cursor
.owned_buffer:
    or byte [edx + 0xc], 8
.initialize_cursor:
    mov eax, dword [edx + 8]
    mov dword [edx], eax
    mov dword [edx + 4], 0
    pop edx
    ret
