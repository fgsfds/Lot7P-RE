bits 32

; Configure music callbacks 2.
; EAX: callback record. Preserve the probe, code-object callback bindings, and error translation.
configure_music_callbacks_2:
    push ebx
    push edx
    mov edx, eax
    call FUNCTION_2D8E4
    xor ebx, ebx
    test eax, eax
    je short .bind_callbacks
    mov ebx, 1
    mov eax, 0xffffffff
    mov dword [MUSIC_ERROR], ebx
    pop edx
    pop ebx
    ret
.bind_callbacks:
    mov dword [edx], CODE_2D76C
    mov dword [edx + 4], CODE_2D710
    mov dword [edx + 0xc], CODE_2D77C
    mov dword [edx + 0x10], CODE_2D6D4
    mov dword [edx + 0x18], CODE_2D784
    mov dword [edx + 0x24], CODE_2D7A4
    mov dword [edx + 0x28], CODE_2D7CC
    mov dword [edx + 8], ebx
    mov dword [edx + 0x14], ebx
    mov dword [edx + 0x1c], ebx
    mov eax, edx
    mov dword [edx + 0x20], ebx
    call FUNCTION_2BB58
    test eax, eax
    je short .return
    mov edx, 1
    mov ebx, 0xffffffff
    mov dword [MUSIC_ERROR], edx
.return:
    mov eax, ebx
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
