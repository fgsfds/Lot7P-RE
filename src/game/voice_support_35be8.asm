bits 32

; Clear the voice critical state and nesting depth.
voice_support_35be8:
    mov word [STATE_332C], 0
    mov word [VOICE_CRITICAL_DEPTH], 0
    ret
