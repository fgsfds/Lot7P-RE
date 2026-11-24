bits 32

; Music fade tick.
; EAX: current task. Advance the fixed-point control value; completion removes this task and clears its global pointer.
music_fade_tick:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, eax
    mov eax, dword [FADE_STEP]
    mov ebx, dword [FADE_ACCUMULATOR]
    add ebx, eax
    mov ecx, dword [FADE_TICKS_REMAINING]
    mov dword [FADE_ACCUMULATOR], ebx
    test ecx, ecx
    jne short .fade_step
    mov eax, dword [FADE_TARGET]
    call SET_MUSIC_CONTROL
    mov eax, edx
    call REMOVE_TASK
    mov dword [MUSIC_FADE_TASK], ecx
    jmp short .return
.fade_step:
    mov edi, dword [FADE_LAST_VALUE]
    mov eax, ebx
    lea esi, [ecx - 1]
    shr eax, 7
    mov dword [FADE_TICKS_REMAINING], esi
    cmp eax, edi
    je short .return
    mov dword [FADE_LAST_VALUE], eax
    call SET_MUSIC_CONTROL
.return:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
