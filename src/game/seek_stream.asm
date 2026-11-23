bits 32

; Seek a buffered stream while preserving pending output and reusable input-buffer ranges.
; EAX: stream, EDX: signed offset, EBX: origin. Preserve all stream flags and buffered-offset paths.
seek_stream:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov ecx, eax
    mov esi, ebx
    test byte [eax + 0xc], 2
    je near .prepare_input
    test ebx, ebx
    jne short .flush_output
    test edx, edx
    jge short .flush_output
    test byte [eax + 0xd], 0x10
    je short .invalid_seek
    call FLUSH_STREAM
.invalid_seek:
    call ERRNO_ADDRESS
    mov dword [eax], 9
    mov eax, 0xffffffff
    jmp near .return
.flush_output:
    test byte [ecx + 0xd], 0x10
    je short .adjust_output_offset
    mov eax, ecx
    call FLUSH_STREAM
    jmp short .seek_output_handle
.adjust_output_offset:
    cmp esi, 1
    jne short .reset_output_buffer
    sub edx, dword [ecx + 4]
.reset_output_buffer:
    mov eax, dword [ecx + 8]
    mov dword [ecx], eax
    mov dword [ecx + 4], 0
.seek_output_handle:
    and byte [ecx + 0xc], 0xef
    mov ebx, esi
    mov eax, dword [ecx + 0x10]
    call SEEK_HANDLE
    cmp eax, -1
    jne near .success
    jmp near .return
.prepare_input:
    cmp dword [eax + 8], 0
    jne short .input_buffer_ready
    call ALLOCATE_STREAM_BUFFER
.input_buffer_ready:
    cmp dword [ecx + 4], 0
    jne short .check_input_mode
    test byte [ecx + 0xd], 0x20
    jne short .check_input_mode
    mov eax, ecx
    call REFILL_STREAM
.check_input_mode:
    test byte [ecx + 0xc], 4
    jne near .seek_needed
    cmp esi, 1
    jne short .resolve_position
    test edx, edx
    jle short .resolve_position
    cmp edx, dword [ecx + 4]
    jge short .resolve_position
    add dword [ecx], edx
    xor eax, eax
    sub dword [ecx + 4], edx
    jmp near .return
.resolve_position:
    mov eax, ecx
    call TELL_STREAM
    mov edi, eax
    mov dword [ebp - 4], eax
    cmp eax, -1
    je near .invalid_seek
    cmp esi, 1
    jb short .seek_from_start
    jbe short .seek_from_current
    cmp esi, 2
    je short .seek_from_end
    jmp near .invalid_seek
.seek_from_start:
    test esi, esi
    je short .check_position
    jmp near .invalid_seek
.seek_from_current:
    add edx, eax
    xor esi, esi
.check_position:
    test edx, edx
    jge short .reuse_buffer
    jmp near .invalid_seek
.seek_from_end:
    mov ebx, esi
    mov eax, dword [ecx + 0x10]
    call SEEK_HANDLE
    cmp eax, -1
    je near .return
    mov eax, dword [ecx + 0x10]
    call TELL_HANDLE
    mov edx, eax
.reuse_buffer:
    mov edi, edx
    and byte [ecx + 0xc], 0xef
    sub edi, dword [ebp - 4]
    cmp edi, dword [ecx + 4]
    jge short .seek_needed
    mov eax, dword [ecx + 8]
    sub eax, dword [ecx]
    cmp edi, eax
    jl short .seek_needed
    cmp esi, 2
    jne short .reset_input_buffer
    mov edx, dword [ebp - 4]
    mov eax, dword [ecx + 0x10]
    xor ebx, ebx
    add edx, dword [ecx + 4]
    call SEEK_HANDLE
.reset_input_buffer:
    add dword [ecx], edi
    xor eax, eax
    sub dword [ecx + 4], edi
    jmp short .return
.seek_needed:
    mov eax, dword [ecx + 8]
    mov dword [ecx], eax
    mov dword [ecx + 4], 0
    cmp esi, 2
    jne short .seek_input_handle
    test byte [ecx + 0xc], 4
    je short .success
.seek_input_handle:
    and byte [ecx + 0xc], 0xfb
    mov ebx, esi
    mov eax, dword [ecx + 0x10]
    call SEEK_HANDLE
    cmp eax, -1
    je short .return
.success:
    xor eax, eax
.return:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
