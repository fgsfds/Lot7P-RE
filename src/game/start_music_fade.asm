bits 32

; Start music fade.
; EAX: target control value, EDX: duration. Preserve signed divisions and 7-bit fractional arithmetic.
; The duration quotient is reused as a divisor without clamping or adding a zero check.
start_music_fade:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebx, eax
    mov ecx, dword [MUSIC_FADE_TASK]
    test ecx, ecx
    je short .target_nonnegative
    je short .target_nonnegative
    mov eax, ecx
    xor edi, edi
    call REMOVE_TASK
    mov dword [MUSIC_FADE_TASK], edi
.target_nonnegative:
    test ebx, ebx
    jge short .clamp_target
    xor eax, eax
    jmp short .target_ready
.clamp_target:
    mov eax, ebx
.target_ready:
    cmp eax, 0xff
    jle short .query_device
    mov eax, 0xff
.query_device:
    mov ebp, dword [MUSIC_DEVICE]
    mov ecx, eax
    cmp ebp, -1
    jne short .current_value_ready
    xor ebx, ebx
    jmp short .calculate_step
.current_value_ready:
    call GET_MUSIC_CONTROL
    mov ebx, eax
.calculate_step:
    mov esi, 0x19
    mov eax, edx
    sar edx, 0x1f
    idiv esi
    mov edx, ecx
    sub edx, ebx
    mov dword [FADE_TICKS_REMAINING], eax
    shl edx, 7
    mov esi, eax
    mov eax, edx
    sar edx, 0x1f
    idiv esi
    mov dword [FADE_LAST_VALUE], ebx
    mov dword [FADE_TARGET], ecx
    shl ebx, 7
    xor ecx, ecx
    mov dword [FADE_ACCUMULATOR], ebx
    mov ebx, 1
    mov edx, 0x28
    mov dword [FADE_STEP], eax
    mov eax, MUSIC_FADE_CALLBACK
    call CREATE_TASK
    mov dword [MUSIC_FADE_TASK], eax
    test eax, eax
    jne short .activate
    mov dword [MUSIC_ERROR], 4
    mov eax, 0xfffffffe
    jmp short .return
.activate:
    call ACTIVATE_TASKS
    xor eax, eax
.return:
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
