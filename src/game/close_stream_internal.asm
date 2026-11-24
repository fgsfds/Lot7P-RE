bits 32

; Validate the registered stream, flush, close its handle, and free owned resources.
close_stream_internal:
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 0x10
    mov ecx, eax
    mov eax, dword [STREAM_LIST]
.find_stream:
    test eax, eax
    jne short .compare_slot
.invalid_stream:
    mov eax, 0xffffffff
    jmp near .done
.compare_slot:
    cmp ecx, dword [eax + 4]
    je short .stream_found
    mov eax, dword [eax]
    jmp short .find_stream
.stream_found:
    cmp dword [ecx + 0xc], 0
    je short .invalid_stream
    xor esi, esi
    test byte [ecx + 0xd], 0x10
    je short .synchronize_position
    mov eax, ecx
    call FLUSH_STREAM
    mov esi, eax
.synchronize_position:
    mov eax, ecx
    call TELL_STREAM
    mov edx, eax
    cmp eax, -1
    je short .close_handle
    mov eax, dword [ecx + 0x10]
    xor ebx, ebx
    call SEEK_HANDLE
.close_handle:
    mov eax, dword [ecx + 0x10]
    call CLOSE_HANDLE
    or esi, eax
    test byte [ecx + 0xc], 8
    je short .delete_temporary
    mov eax, dword [ecx + 8]
    call RELEASE_MEMORY
    mov dword [ecx + 8], 0
.delete_temporary:
    test byte [ecx + 0xd], 8
    je short .result
    xor edx, edx
    lea eax, [ebp - 0x10]
    mov dl, byte [ecx + 0x19]
    call MAKE_TEMP_NAME
    lea eax, [ebp - 0x10]
    call DELETE_FILE
.result:
    mov eax, esi
.done:
    mov esp, ebp
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
