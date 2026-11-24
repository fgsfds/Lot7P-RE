bits 32

; Flush buffered output or seek back unread input and restore the buffer cursor.
flush_stream:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    xor esi, esi
    test byte [eax + 0xc], 2
    jne short .flush_pending
    call ERRNO_ADDRESS
    mov dword [eax], 4
    mov eax, 0xffffffff
    jmp near .done
.flush_pending:
    test byte [eax + 0xd], 0x10
    je short .discard_input
    and byte [eax + 0xd], 0xef
    test byte [eax + 0xc], 2
    je near .reset_buffer
    cmp dword [eax + 8], 0
    je short .reset_buffer
    mov ebx, dword [eax + 4]
    mov edx, dword [eax + 8]
    mov eax, dword [eax + 0x10]
    call RAW_WRITE_HANDLE
    cmp eax, dword [ecx + 4]
    je short .check_write_error
    call ERRNO_ADDRESS
    mov dword [eax], 0xc
    mov esi, 0xffffffff
    jmp short .mark_error
.check_write_error:
    cmp eax, -1
    jne short .reset_buffer
    mov esi, eax
    jmp short .mark_error
.discard_input:
    cmp dword [eax + 8], 0
    je short .reset_buffer
    and byte [eax + 0xc], 0xef
    mov eax, dword [eax + 4]
    test eax, eax
    je short .check_seek_result
    mov edx, eax
    mov ebx, 1
    neg edx
    mov eax, dword [ecx + 0x10]
    call SEEK_HANDLE
.check_seek_result:
    cmp eax, -1
    jne short .reset_buffer
    mov esi, eax
.mark_error:
    or byte [ecx + 0xc], 0x20
.reset_buffer:
    mov eax, dword [ecx + 8]
    mov dword [ecx], eax
    mov eax, esi
    mov dword [ecx + 4], 0
.done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
