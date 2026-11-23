bits 32

; Read sample bytes after a 44-byte file header into the selected cache slot.
; EAX: filename, EDX: cache offset. Read at most 8000h bytes after seeking past 2Ch bytes.
; Return the read result through EAX, retaining the original handle-call sequence.
load_sample_file:
    push ebx
    push ecx
    push esi
    mov esi, edx
    push strict dword 0x100
    push strict dword 0x202
    push eax
    call OPEN_HANDLE
    mov ecx, eax
    add esp, 0xc
    mov edx, 0x2c
    xor ebx, ebx
    call SEEK_HANDLE
    mov edx, dword [AUDIO_SAMPLE_CACHE]
    add edx, esi
    mov eax, ecx
    mov ebx, 0x8000
    call READ_HANDLE
    mov edx, eax
    mov eax, ecx
    call CLOSE_HANDLE
    mov eax, edx
    pop esi
    pop ecx
    pop ebx
    ret
