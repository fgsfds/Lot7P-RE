bits 32

; Music runtime operation at original retail campaign entry 0x31be0; preserve channel fields, callbacks, and record ordering.
music_operation_31be0:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    sub esp, 4
    mov dword [ebp - 0x10], eax
    mov ebx, edx
    cmp edx, 1
    jae short .branch_1a
    mov ebx, 1
    jmp short .branch_24
.branch_1a:
    cmp edx, 0x7f
    jbe short .branch_24
    mov ebx, 0x7f
.branch_24:
    pushfw
    cli
    mov ecx, dword [ebp - 0x10]
    call VOICE_ENTER_CRITICAL
    lea eax, [ecx*8]
    add eax, ecx
    mov esi, MUSIC_CHANNELS
    xor ecx, ecx
    mov byte [nosplit eax*2 + STATE_F5B3D], bl
    jmp short .branch_63
.branch_48:
    test byte [esi + 0x13], 1
    je short .branch_5f
    mov dl, byte [ebp - 0x10]
    cmp dl, byte [esi + 0x1d]
    jne short .branch_5f
    mov edx, ebx
    mov eax, ecx
    call MUSIC_OPERATION_317A8
.branch_5f:
    inc ecx
    add esi, 0x21
.branch_63:
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    cmp ecx, eax
    jb short .branch_48
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
