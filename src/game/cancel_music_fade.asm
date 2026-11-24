bits 32

; Cancel music fade.
; Remove the saved task when nonnull and clear its pointer.
cancel_music_fade:
    push ebx
    push edx
    mov edx, dword [MUSIC_FADE_TASK]
    test edx, edx
    je short .return
    mov eax, edx
    xor ebx, ebx
    call REMOVE_TASK
    mov dword [MUSIC_FADE_TASK], ebx
.return:
    pop edx
    pop ebx
    ret
