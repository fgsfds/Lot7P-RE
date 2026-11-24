bits 32

; Refill from the console or DOS handle, maintaining EOF and error flags.
refill_stream:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    cmp dword [eax + 8], 0
    jne short .check_flush
    call ALLOCATE_STREAM_BUFFER
.check_flush:
    test byte [ecx + 0xd], 0x20
    je short .reset_buffer
    test byte [ecx + 0xd], 6
    je short .reset_buffer
    mov eax, 0x2000
    call FLUSH_STREAMS_WITH_FLAGS
.reset_buffer:
    and byte [ecx + 0xc], 0xfb
    mov eax, dword [ecx + 8]
    mov dword [ecx], eax
    mov eax, dword [ecx + 0xc]
    and eax, strict dword 0x2400
    cmp eax, strict dword 0x2400
    jne short .read_handle
    cmp dword [ecx + 0x10], 0
    jne short .read_handle
    mov dword [ecx + 4], 0
    call READ_CONSOLE_INPUT
    cmp eax, -1
    je short .check_result
    mov edx, dword [ecx]
    mov byte [edx], al
    mov dword [ecx + 4], 1
    jmp short .check_result
.read_handle:
    test byte [ecx + 0xd], 4
    je short .buffer_capacity
    mov ebx, 1
    jmp short .perform_read
.buffer_capacity:
    mov ebx, dword [ecx + 0x14]
.perform_read:
    mov edx, dword [ecx]
    mov eax, dword [ecx + 0x10]
    call READ_STREAM_HANDLE
    mov dword [ecx + 4], eax
.check_result:
    cmp dword [ecx + 4], 0
    jg short .done
    jne short .mark_error
    or byte [ecx + 0xc], 0x10
    jmp short .done
.mark_error:
    or byte [ecx + 0xc], 0x20
    mov dword [ecx + 4], 0
.done:
    mov eax, dword [ecx + 4]
    pop edx
    pop ecx
    pop ebx
    ret
