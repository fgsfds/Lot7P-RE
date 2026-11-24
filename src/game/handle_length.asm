bits 32

; Find the file length by seeking to the end and restoring the current position.
handle_length:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov ecx, eax
    mov ebx, 1
    xor edx, edx
    call SEEK_HANDLE
    mov esi, eax
    cmp eax, -1
    je short .done
    mov ebx, 2
    mov eax, ecx
    xor edx, edx
    call SEEK_HANDLE
    mov edx, esi
    mov edi, eax
    xor ebx, ebx
    mov eax, ecx
    call SEEK_HANDLE
    mov eax, edi
.done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
