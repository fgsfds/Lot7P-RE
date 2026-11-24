bits 32

; Edition-specific zero alignment before the IRQ/configuration tables.
shared_audio_leading_alignment:
    times LEADING_PADDING_BYTES db 0
