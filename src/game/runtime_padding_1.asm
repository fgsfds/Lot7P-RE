bits 32

; Zero-filled alignment before the pattern-fill helpers.
; Explicit zero-filled reserved/alignment bytes; no original-image fallback.
runtime_padding_1:
    times 4 db 0
