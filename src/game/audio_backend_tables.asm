bits 32

; Audio/library operation at retail campaign 0x267d0; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_tables:
.irq_vectors:
    dd 0, 0, 0x0a, 0x0b, 0, 0x0d, 0, 0x0f
.irq_masks:
    dd 0, 0, 0xfb, 0xf7, 0, 0xdf, 0, 0x7f
.bytes_per_frame:
    dd 1, 2, 2, 4
.capabilities:
; Seven 20-byte records: two backend words, format mask, minimum and maximum rate.
    dd 0, 0, 0, 0, 0
    dd 1, 0, 0, 4000, 23000
    dd 1, 1, 1, 4000, 44100
    dd 1, 0, 0, 4000, 23000
    dd 1, 1, 1, 4000, 44100
    dd 0, 0, 0, 0, 0
    dd 1, 1, 3, 5000, 44100
