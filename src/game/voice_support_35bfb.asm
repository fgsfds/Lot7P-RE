bits 32

; Increment the word-sized voice critical nesting depth.
voice_support_35bfb:
    inc word [VOICE_CRITICAL_DEPTH]
    ret
