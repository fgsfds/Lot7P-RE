bits 32

; Music engine operation at original retail campaign entry 0x33300; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_33300:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ecx, eax
    pushfw
    cli
    mov ebx, ecx
    call VOICE_ENTER_CRITICAL
    lea eax, [ebx*8]
    add eax, ebx
    add eax, eax
    test edx, edx
    je short .branch_29
    or byte [eax + MUSIC_NOTE_RECORDS], 1
    jmp short .branch_7e
.branch_29:
    mov dh, byte [eax + MUSIC_NOTE_RECORDS]
    and dh, 0xfe
    xor ebx, ebx
    mov byte [eax + MUSIC_NOTE_RECORDS], dh
    jmp short .branch_72
.branch_3c:
    lea eax, [ebx*4]
    cmp cl, byte [eax + STATE_F5ABE]
    jne short .branch_71
    test byte [eax + STATE_F5ABC], 1
    je short .branch_71
    cmp byte [eax + STATE_F5ABD], 0
    je short .branch_71
    xor edx, edx
    mov al, byte [eax + STATE_F5ABD]
    mov dl, cl
    and eax, strict dword 0xff
    call MUSIC_OPERATION_32DD0
.branch_71:
    inc ebx
.branch_72:
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    cmp ebx, eax
    jb short .branch_3c
.branch_7e:
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
