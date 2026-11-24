bits 32

; Configure music callbacks 0.
; EDX: callback record. Preserve probe results, explicit code pointers, optional callbacks, and zero slots.
configure_music_callbacks_0:
    push ebx
    push ecx
    mov ebx, eax
    call FUNCTION_2D094
    xor ecx, ecx
    test eax, eax
    jne short .bind_callbacks
    mov ebx, 5
    mov eax, 0xffffffff
    mov dword [MUSIC_ERROR], ebx
    pop ecx
    pop ebx
    ret
.bind_callbacks:
    mov eax, ebx
    call FUNCTION_2CC80
    mov dword [edx], CODE_2CD40
    mov dword [edx + 4], CODE_2CE34
    mov dword [edx + 0xc], CODE_2CF48
    mov dword [edx + 0x10], CODE_2D00C
    mov dword [edx + 0x18], CODE_2D028
    mov dword [edx + 8], ecx
    mov dword [edx + 0x14], ecx
    mov dword [edx + 0x1c], ecx
    mov dword [edx + 0x20], ecx
    mov dword [edx + 0x24], ecx
    mov dword [edx + 0x28], ecx
    cmp ebx, 1
    jb short .check_device
    jbe short .install_record
    cmp ebx, 2
    jmp short .install_record
.check_device:
    test ebx, ebx
    jne short .install_record
    call FUNCTION_27374
    test eax, eax
    je short .no_optional_callbacks
    call FUNCTION_274DC
    mov dword [edx + 0x24], CODE_272C8
    mov dword [edx + 0x28], CODE_27224
    jmp short .install_record
.no_optional_callbacks:
    mov dword [edx + 0x24], ecx
    mov dword [edx + 0x28], ecx
.install_record:
    mov eax, edx
    call FUNCTION_2BB58
    test eax, eax
    je short .return
    mov edx, 1
    mov ecx, 0xffffffff
    mov dword [MUSIC_ERROR], edx
.return:
    mov eax, ecx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
