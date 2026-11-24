bits 32

; Reopen stream.
; Find the supplied stream in the registered list, close its current handle if needed, and reopen its slot.
reopen_stream:
    push ecx
    push esi
    mov esi, eax
    mov ecx, ebx
    mov eax, dword [STREAM_LIST]
.find_stream:
    test eax, eax
    jne short .stream_found
    call ERRNO_ADDRESS
    mov dword [eax], 4
    xor eax, eax
    jmp short .return
.stream_found:
    cmp ecx, dword [eax + 4]
    je short .open_mode_ready
    mov eax, dword [eax]
    jmp short .find_stream
.open_mode_ready:
    test byte [ecx + 0xc], 3
    je short .open_again
    mov eax, ecx
    call CLOSE_STREAM_INTERNAL
.open_again:
    mov eax, esi
    xor ebx, ebx
    and dword [ecx + 0xc], strict dword 0x4000
    call OPEN_STREAM_HANDLE
.return:
    pop esi
    pop ecx
    ret
