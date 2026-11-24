bits 32

; Format through the stream callback, restoring buffering and previous status flags.
format_stream:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov esi, eax
    mov edi, dword [eax + 0xc]
    and edi, 0x30
    and byte [eax + 0xc], 0xcf
    mov dword [ebp - 4], edi
    cmp dword [eax + 8], 0
    jne short .buffer_ready
    call ALLOCATE_STREAM_BUFFER
.buffer_ready:
    xor edi, edi
    test byte [esi + 0xd], 4
    je short .format
    and byte [esi + 0xd], 0xfb
    mov edi, 1
    or byte [esi + 0xd], 1
.format:
    mov ecx, FORMAT_EMIT_BYTE
    mov eax, esi
    call FORMAT_OUTPUT
    mov edx, eax
    test edi, edi
    je short .check_error
    and byte [esi + 0xd], 0xfe
    mov eax, esi
    or byte [esi + 0xd], 4
    call FLUSH_STREAM
.check_error:
    test byte [esi + 0xc], 0x20
    je short .restore_status
    mov edx, 0xffffffff
.restore_status:
    mov ebx, dword [ebp - 4]
    mov eax, edx
    or dword [esi + 0xc], ebx
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
