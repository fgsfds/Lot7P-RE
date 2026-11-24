bits 32

; Audio/library operation at retail campaign 0x2b510; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
midi_channel_payload_lengths:
    times 8 dd 0 ; statuses below 80h
    dd 2, 2, 2, 2, 1, 1, 2, 0 ; high status nibbles 8h through Fh
