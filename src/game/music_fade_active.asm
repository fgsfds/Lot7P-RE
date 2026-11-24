bits 32

; Music fade active.
; Return one when the saved fade-task pointer is nonzero, otherwise zero.
music_fade_active:
    cmp dword [MUSIC_FADE_TASK], 0
    setne al
    and eax, 0xff
    ret
