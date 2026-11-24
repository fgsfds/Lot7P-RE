bits 32

; Music engine operation at original retail campaign entry 0x325e0; retain record accesses, callbacks, port I/O, and flag handling.
music_operation_325e0:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    mov ebx, eax
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    xor edx, edx
.branch_11:
    lea eax, [ebx*8]
    mov ebx, dword [nosplit eax + edx*2 + STATE_F59BA]
    sar ebx, 0x10
    cmp ebx, -1
    je short .branch_33
    mov eax, edx
    call MUSIC_OPERATION_32540
    test ax, ax
    jne short .branch_39
.branch_33:
    inc edx
    cmp edx, 4
    jl short .branch_11
.branch_39:
    call VOICE_LEAVE_CRITICAL
    popfw
    cmp edx, 4
    setne al
    xor ah, ah
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
    nop
