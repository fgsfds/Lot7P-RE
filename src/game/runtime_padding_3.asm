bits 32

; Reserved zero bytes preceding the music error table.
; Explicit zero-filled reserved/alignment bytes; no original-image fallback.
runtime_padding_3:
    times 13 db 0
