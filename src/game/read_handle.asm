bits 32

; Read EAX handle into EDX buffer for EBX bytes, preserving binary and text translation paths.
read_handle:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x10
    push eax
    mov edi, edx
    mov ecx, ebx
    call GET_HANDLE_FLAGS
    mov edx, eax
    mov dword [ebp - 0xc], eax
    test eax, eax
    jne short .check_access
    call ERRNO_ADDRESS
    mov dword [eax], 4
.error_result:
    mov eax, 0xffffffff
    jmp near .done
.check_access:
    test dl, 1
    jne short .select_translation
    call ERRNO_ADDRESS
    mov dword [eax], 6
    jmp short .error_result
.select_translation:
    test dl, 0x40
    je short .text_read
    mov bx, word [ebp - 0x14]
    mov edx, edi
    mov ah, 0x3f
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov dword [ebp - 0x10], eax
    mov dword [ebp - 8], eax
    test eax, eax
    jge near .result
.dos_error:
    movzx eax, word [ebp - 0x10]
    call SET_DOS_ERROR
    jmp short .done
.text_read:
    mov dword [ebp - 8], 0
    mov dword [ebp - 4], ebx
.read_chunk:
    mov bx, word [ebp - 0x14]
    mov ecx, dword [ebp - 4]
    mov edx, edi
    mov ah, 0x3f
    int 0x21
    rcl eax, 1
    ror eax, 1
    mov esi, eax
    mov dword [ebp - 0x10], eax
    test eax, eax
    jl short .dos_error
    je short .result
    mov eax, edi
    mov edx, edi
    xor ebx, ebx
    add esi, edi
    jmp short .more_chunk_bytes
.translate_byte:
    cmp byte [eax], 0x1a
    je short .chunk_complete
    cmp byte [eax], 0xd
    je short .next_byte
    mov cl, byte [eax]
    inc ebx
    mov byte [edx], cl
    inc edx
.next_byte:
    inc eax
.more_chunk_bytes:
    cmp eax, esi
    jb short .translate_byte
.chunk_complete:
    add dword [ebp - 8], ebx
    sub dword [ebp - 4], ebx
    add edi, ebx
    test byte [ebp - 0xb], 0x20
    jne short .result
    cmp dword [ebp - 4], 0
    jne short .read_chunk
.result:
    mov eax, dword [ebp - 8]
.done:
    leave
    pop edi
    pop esi
    pop ecx
    ret
