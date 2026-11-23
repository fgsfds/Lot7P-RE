bits 32

; Read complete stream items through binary-buffer or text-translation paths.
; EAX: destination, EDX: item size, EBX: item count, ECX: stream.
; Preserve 32-bit size multiplication and complete-item division after short reads.
read_stream_items:
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 4
    push eax
    push edx
    test byte [ecx + 0xc], 1
    jne short .multiply_size
    call ERRNO_ADDRESS
    mov dword [eax], 4
    xor eax, eax
    or byte [ecx + 0xc], 0x20
    jmp near .return
.multiply_size:
    imul ebx, edx
    test ebx, ebx
    jne short .prepare_buffer
    mov eax, ebx
    jmp near .return
.prepare_buffer:
    cmp dword [ecx + 8], 0
    jne short .mode_check
    mov eax, ecx
    call ALLOCATE_STREAM_BUFFER
.mode_check:
    mov dword [ebp - 4], 0
    test byte [ecx + 0xc], 0x40
    je near .text_read
    mov esi, ebx
.binary_loop:
    cmp dword [ecx + 4], 0
    je short .read_more
    mov edi, dword [ecx + 4]
    cmp edi, esi
    jbe short .copy_buffered
    mov edi, esi
.copy_buffered:
    mov eax, dword [ebp - 8]
    add dword [ebp - 4], edi
    mov ebx, edi
    mov edx, dword [ecx]
    sub esi, edi
    call COPY_BYTES
    add dword [ecx], edi
    add dword [ebp - 8], edi
    sub dword [ecx + 4], edi
.read_more:
    test esi, esi
    je near .count_items
    cmp esi, dword [ecx + 0x14]
    jae short .direct_read
    test byte [ecx + 0xd], 4
    je short .refill_buffer
.direct_read:
    mov ebx, esi
    test byte [ecx + 0xd], 4
    jne short .handle_read
    cmp esi, strict dword 0x200
    jbe short .handle_read
    and bh, 0xfe
    xor bl, bl
.handle_read:
    mov edx, dword [ebp - 8]
    mov eax, dword [ecx + 0x10]
    call READ_STREAM_HANDLE
    cmp eax, -1
    jne short .read_succeeded
    or byte [ecx + 0xc], 0x20
    jmp short .count_items
.read_succeeded:
    test eax, eax
    jne short .update_counts
    or byte [ecx + 0xc], 0x10
    jmp short .count_items
.update_counts:
    add dword [ebp - 8], eax
    add dword [ebp - 4], eax
    sub esi, eax
    jmp short .binary_loop
.refill_buffer:
    mov eax, ecx
    call REFILL_STREAM
    test eax, eax
    je short .count_items
    jmp near .binary_loop
.text_read:
    mov esi, dword [ebp - 8]
    lea edx, [esi + ebx]
.text_byte:
    mov eax, ecx
    call READ_TEXT_BYTE
    mov byte [esi], al
    test byte [ecx + 0xc], 0x30
    jne short .count_items
    inc esi
    inc dword [ebp - 4]
    cmp esi, edx
    jne short .text_byte
.count_items:
    mov eax, dword [ebp - 4]
    xor edx, edx
    div dword [ebp - 0xc]
.return:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    ret
