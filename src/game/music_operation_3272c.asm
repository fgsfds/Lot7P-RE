bits 32

; Music engine operation at original retail campaign entry 0x3272c; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_3272c:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor edx, edx
.branch_13:
    lea ebx, [nosplit edx*2]
    mov eax, dword [ebx + ecx*8 + STATE_F59BA]
    sar eax, 0x10
    cmp eax, -1
    je short .branch_2e
    call MUSIC_OPERATION_323FC
.branch_2e:
    inc edx
    cmp edx, 4
    jl short .branch_13
    xor edx, edx
.branch_36:
    lea eax, [nosplit edx*2]
    mov ebx, dword [eax + ecx*8 + STATE_F59BA]
    sar ebx, 0x10
    cmp ebx, -1
    je short .branch_64
    mov eax, ebx
    mov esi, ebx
    shl eax, 5
    test byte [esi + eax + STATE_F55AF], 1
    je short .branch_64
    mov eax, ebx
    call MUSIC_OPERATION_32630
.branch_64:
    inc edx
    cmp edx, 4
    jl short .branch_36
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
