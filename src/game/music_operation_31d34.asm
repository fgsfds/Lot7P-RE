bits 32

; Music runtime operation at original retail campaign entry 0x31d34; preserve channel fields, callbacks, and record ordering.
music_operation_31d34:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    mov ecx, eax
    test edx, edx
    jge short .branch_10
    xor edx, edx
    jmp short .branch_1a
.branch_10:
    cmp edx, 0x7f
    jle short .branch_1a
    mov edx, 0x7f
.branch_1a:
    cmp byte [MUSIC_RUNTIME_FLAG], 0
    je short .branch_36
    mov dl, byte [edx + STATE_3468]
    xor eax, eax
    mov ax, cx
    and edx, strict dword 0xff
    jmp short .branch_3d
.branch_36:
    xor eax, eax
    mov ax, cx
    add edx, edx
.branch_3d:
    mov word [nosplit eax*2 + STATE_F5D7C], dx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov esi, MUSIC_CHANNELS
    xor ebx, ebx
    jmp short .branch_8c
.branch_56:
    test byte [esi + 0x13], 1
    je short .branch_88
    xor eax, eax
    mov al, byte [esi + 0x1d]
    lea edx, [eax*8]
    add edx, eax
    add edx, edx
    add edx, strict dword STATE_F5B3C
    cmp cx, word [edx + 4]
    jne short .branch_88
    mov dl, byte [edx + 1]
    and edx, strict dword 0xff
    mov eax, ebx
    call MUSIC_OPERATION_317A8
.branch_88:
    inc ebx
    add esi, 0x21
.branch_8c:
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    cmp ebx, eax
    jb short .branch_56
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0xc]
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    nop
