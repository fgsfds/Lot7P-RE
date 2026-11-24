bits 32

; Audio/library operation at retail campaign 0x27b60; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_irq_tables_27b60:
.irq_vectors:
    dd 0, 0, 0x0a, 0x0b, 0, 0x0d, 0, 0x0f
.irq_masks:
    dd 0, 0, 0xfb, 0xf7, 0, 0xdf, 0, 0x7f
