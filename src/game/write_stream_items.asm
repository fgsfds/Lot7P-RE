bits 32

; EAX source, EDX item size, EBX item count, ECX stream; return completed items.
write_stream_items:
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x10
    mov edi, eax
    mov dword [ebp - 0x10], edx
    mov esi, ebx
    test byte [ecx + 0xc], 2
    jne short .writable
    call ERRNO_ADDRESS
    mov dword [eax], 4
    xor eax, eax
    or byte [ecx + 0xc], 0x20
    jmp near .done
.writable:
    imul esi, edx
    test esi, esi
    jne short .ensure_buffer
    mov eax, esi
    jmp near .done
.ensure_buffer:
    cmp dword [ecx + 8], 0
    jne short .save_status
    mov eax, ecx
    call ALLOCATE_STREAM_BUFFER
.save_status:
    mov eax, dword [ecx + 0xc]
    mov dword [ebp - 8], 0
    and eax, 0x30
    and byte [ecx + 0xc], 0xcf
    mov dword [ebp - 0xc], eax
    test byte [ecx + 0xc], 0x40
    je near .text_write
    mov dword [ebp - 4], esi
.binary_loop:
    cmp dword [ecx + 4], 0
    jne short .buffered_write
    mov eax, dword [ebp - 4]
    cmp eax, dword [ecx + 0x14]
    jb short .buffered_write
    mov esi, eax
    and si, 0xfe00
    test esi, esi
    jne short .direct_write
    mov esi, eax
.direct_write:
    mov edx, edi
    mov ebx, esi
    mov eax, dword [ecx + 0x10]
    call WRITE_HANDLE
    cmp eax, esi
    je short .check_write_error
    call ERRNO_ADDRESS
    mov dword [eax], 0xc
.mark_error:
    or byte [ecx + 0xc], 0x20
    jmp short .advance_chunk
.check_write_error:
    cmp esi, -1
    jne short .advance_chunk
    jmp short .mark_error
.buffered_write:
    mov esi, dword [ecx + 0x14]
    sub esi, dword [ecx + 4]
    cmp esi, dword [ebp - 4]
    jbe short .copy_chunk
    mov esi, dword [ebp - 4]
.copy_chunk:
    mov edx, edi
    mov ebx, esi
    mov eax, dword [ecx]
    call COPY_BYTES
    add dword [ecx], esi
    add dword [ecx + 4], esi
    or byte [ecx + 0xd], 0x10
    mov eax, dword [ecx + 4]
    cmp eax, dword [ecx + 0x14]
    je short .flush_buffer
    test byte [ecx + 0xd], 4
    je short .advance_chunk
.flush_buffer:
    mov eax, ecx
    call FLUSH_STREAM
.advance_chunk:
    add dword [ebp - 8], esi
    add edi, esi
    sub dword [ebp - 4], esi
    je short .check_error
    test byte [ecx + 0xc], 0x20
    je near .binary_loop
    jmp short .check_error
.text_write:
    xor ebx, ebx
    test byte [ecx + 0xd], 4
    je short .text_loop
    and byte [ecx + 0xd], 0xfb
    mov ebx, 1
    or byte [ecx + 0xd], 1
.text_loop:
    xor eax, eax
    mov edx, ecx
    mov al, byte [edi]
    call WRITE_TEXT_BYTE
    inc edi
    test byte [ecx + 0xc], 0x30
    jne short .restore_buffering
    inc dword [ebp - 8]
    cmp esi, dword [ebp - 8]
    jne short .text_loop
.restore_buffering:
    test ebx, ebx
    je short .check_error
    and byte [ecx + 0xd], 0xfe
    mov eax, ecx
    or byte [ecx + 0xd], 4
    call FLUSH_STREAM
.check_error:
    test byte [ecx + 0xc], 0x20
    je short .item_count
    mov dword [ebp - 8], 0
.item_count:
    mov eax, dword [ebp - 0xc]
    xor edx, edx
    or dword [ecx + 0xc], eax
    mov eax, dword [ebp - 8]
    div dword [ebp - 0x10]
.done:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    ret
