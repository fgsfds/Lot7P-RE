bits 32

; Configure music callbacks 1.
; EDX: callback record. Preserve device-specific initialization and optional callback replacement.
configure_music_callbacks_1:
    push ecx
    mov ecx, eax
    mov eax, ebx
    call FUNCTION_2DAE8
    xor ebx, ebx
    test eax, eax
    je short .bind_callbacks
    mov ebx, 1
    mov eax, 0xffffffff
    mov dword [MUSIC_ERROR], ebx
    pop ecx
    ret
.bind_callbacks:
    mov dword [edx], CODE_2DB28
    mov dword [edx + 4], CODE_2DB40
    mov dword [edx + 8], CODE_2DB54
    mov dword [edx + 0xc], CODE_2DB68
    mov dword [edx + 0x10], CODE_2DB7C
    mov dword [edx + 0x14], CODE_2DB88
    mov dword [edx + 0x18], CODE_2DB94
    mov dword [edx + 0x1c], ebx
    mov dword [edx + 0x20], ebx
    mov dword [edx + 0x24], ebx
    mov dword [edx + 0x28], ebx
    cmp ecx, 4
    jne short .install_record
    call FUNCTION_27374
    test eax, eax
    je short .install_record
    call FUNCTION_274DC
    mov dword [edx + 0x24], CODE_272C8
    mov dword [edx + 0x28], CODE_27224
.install_record:
    mov eax, edx
    call FUNCTION_2BB58
    test eax, eax
    je short .return
    mov edx, 1
    mov ebx, 0xffffffff
    mov dword [MUSIC_ERROR], edx
.return:
    mov eax, ebx
    pop ecx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
