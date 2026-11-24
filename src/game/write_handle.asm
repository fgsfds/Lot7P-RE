bits 32

; Write EAX handle from EDX buffer for EBX bytes, preserving append and CRLF translation.
write_handle:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x18
    push eax
    push edx
    push ebx
    call GET_HANDLE_FLAGS
    mov edx, eax
    mov dword [ebp - 0x14], eax
    test eax, eax
    jne short .check_access
    call ERRNO_ADDRESS
    mov dword [eax], 4
.error_result:
    mov eax, 0xffffffff
    jmp near .done
.check_access:
    test al, 2
    jne short .check_append
    call ERRNO_ADDRESS
    mov dword [eax], 6
    jmp short .error_result
.check_append:
    test al, 0x80
    je short .select_translation
    mov bx, word [ebp - 0x1c]
    xor edx, eax
    mov al, 2
    mov ah, 0x42
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    shr ecx, 0x10
    int 0x21
    rcl dx, 1
    ror dx, 1
    shl edx, 0x10
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (load-form encoding)
    mov dword [ebp - 0x18], edx
    test edx, edx
    jge short .select_translation
.dos_error:
    movzx eax, word [ebp - 0x18]
    call SET_DOS_ERROR
    jmp near .done
.select_translation:
    test byte [ebp - 0x14], 0x40
    je short .text_write
    mov bx, word [ebp - 0x1c]
    mov edx, dword [ebp - 0x20]
    mov ecx, dword [ebp - 0x24]
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov esi, eax
    mov dword [ebp - 0x18], eax
    test eax, eax
    jl short .dos_error
    cmp eax, dword [ebp - 0x24]
    je near .result
    call ERRNO_ADDRESS
    mov dword [ebp - 0x24], esi
    mov dword [eax], 0xc
    jmp near .result
.text_write:
    call AVAILABLE_STACK_BYTES
    mov esi, eax
    cmp eax, 0xb0
    jae short .buffer_capacity
    call STACK_OVERFLOW
.buffer_capacity:
    mov edi, 0x200
    cmp esi, strict dword 0x230
    jae short .allocate_buffer
    mov edi, 0x80
.allocate_buffer:
    mov eax, edi
    sub esp, eax
    mov eax, esp
    mov dword [ebp - 0x10], eax
    xor eax, eax
    mov dword [ebp - 4], eax
    mov dword [ebp - 8], eax
    mov eax, dword [ebp - 0x20]
    xor esi, esi
    mov dword [ebp - 0xc], eax
.text_loop:
    mov eax, dword [ebp - 4]
    cmp eax, dword [ebp - 0x24]
    jae near .flush_tail
    mov eax, dword [ebp - 0xc]
    cmp byte [eax], 0xa
    jne short .copy_text_byte
    mov eax, dword [ebp - 0x10]
    mov byte [esi + eax], 0xd
    inc esi
    cmp esi, edi
    jne short .copy_text_byte
    mov bx, word [ebp - 0x1c]
    mov edx, eax
    mov ecx, edi
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov esi, eax
    mov dword [ebp - 0x18], eax
    test eax, eax
    jl near .dos_error
    cmp eax, edi
    je short .chunk_flushed
.short_write:
    call ERRNO_ADDRESS
    mov dword [eax], 0xc
    mov eax, dword [ebp - 8]
    add eax, esi
    jmp near .done
.chunk_flushed:
    mov eax, dword [ebp - 4]
    xor esi, esi
    mov dword [ebp - 8], eax
.copy_text_byte:
    mov edx, dword [ebp - 0xc]
    mov eax, dword [ebp - 0x10]
    mov dl, byte [edx]
    inc dword [ebp - 4]
    mov byte [esi + eax], dl
    inc esi
    inc dword [ebp - 0xc]
    cmp esi, edi
    jne short .text_loop
    mov bx, word [ebp - 0x1c]
    mov edx, eax
    mov ecx, edi
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov esi, eax
    mov dword [ebp - 0x18], eax
    test eax, eax
    jl near .dos_error
    cmp eax, edi
    jne short .short_write
    mov eax, dword [ebp - 4]
    xor esi, esi
    mov dword [ebp - 8], eax
    jmp near .text_loop
.flush_tail:
    test esi, esi
    je short .result
    mov bx, word [ebp - 0x1c]
    mov edx, dword [ebp - 0x10]
    mov ecx, esi
    mov ah, 0x40
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov edx, eax
    mov dword [ebp - 0x18], eax
    test eax, eax
    jl near .dos_error
    cmp eax, esi
    je short .result
    call ERRNO_ADDRESS
    mov dword [eax], 0xc
    mov eax, dword [ebp - 8]
    add eax, edx
    jmp short .done
.result:
    mov eax, dword [ebp - 0x24]
.done:
    leave
    pop edi
    pop esi
    pop ecx
    ret
