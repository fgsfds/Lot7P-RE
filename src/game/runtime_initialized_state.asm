bits 32

; Typed initialized-data declarations; selected at assembly time.
runtime_initialized_state:
%if EDITION == 0
.heap_region_sentinel:
    dd STATE_1C24_W2
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_1C24_W2
    dd STATE_1C24_W2
.exit_callbacks:
    dd CODE_239E2_W4
    dd CODE_239E2_W4
    dd CODE_239E2_W4
.sound_music_and_timer_state:
    dd 0xffffffff
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00010000
    dd 0x00000000
.timer_installed_and_exit_registered:
    times 4 db 0
.random_state:
    dd 0x00000001
.saved_fpu_vector_and_selectors:
    dd 0x00000000
    dw 32
    dw 0
.argument_count_and_vector:
    dd 0x00000000
    dd 0x00000000
.stack_selector:
    dw 0
.stack_overflow_message:
    db "Stack Overflow!", 13, 10, 0
.standard_streams:
; Twenty packed 26-byte records: six dwords and one trailing word
    dd 0, 0, 0, 1, 0, 0
    dw 0
    dd 0, 0, 0, 2, 1, 0
    dw 0
    dd 0, 0, 0, 2, 2, 0
    dw 0
    dd 0, 0, 0, 3, 3, 0
    dw 0
    dd 0, 0, 0, 2, 4, 0
    dw 0
; Fifteen inactive stream records
    times 390 db 0
.stream_end_layout_byte:
    db 0x61
.default_stream_translation:
    dd 0x00000100
.stream_list:
    dd STATE_F3520_W4
    times 3 db 0
.audio_backend_initial_state:
; Dword storage slots also accessed through byte/word hardware fields
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000002
    dd 0x00002af8
    dd 0x000000d0
    dd 0xffffffff
    dd 0x00000000
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x00000001
    dd 0x00000007
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00002af8
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000001
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000378
    dd 0x0000000c
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_ECBEC_W4
    dd STATE_ECBEC_W4
    dd 0x00000000
%elif EDITION == 1
.heap_region_sentinel:
    dd STATE_1BC0_W2
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_1BC0_W2
    dd STATE_1BC0_W2
.exit_callbacks:
    dd CODE_1BCE2_W4
    dd CODE_1BCE2_W4
    dd CODE_1BCE2_W4
.sound_music_and_timer_state:
    dd 0xffffffff
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00010000
    dd 0x00000000
.timer_installed_and_exit_registered:
    times 4 db 0
.random_state:
    dd 0x00000001
.saved_fpu_vector_and_selectors:
    dd 0x00000000
    dw 32
    dw 0
.argument_count_and_vector:
    dd 0x00000000
    dd 0x00000000
.stack_selector:
    dw 0
.stack_overflow_message:
    db "Stack Overflow!", 13, 10, 0
.standard_streams:
; Twenty packed 26-byte records: six dwords and one trailing word
    dd 0, 0, 0, 1, 0, 0
    dw 0
    dd 0, 0, 0, 2, 1, 0
    dw 0
    dd 0, 0, 0, 2, 2, 0
    dw 0
    dd 0, 0, 0, 3, 3, 0
    dw 0
    dd 0, 0, 0, 2, 4, 0
    dw 0
; Fifteen inactive stream records
    times 390 db 0
.stream_end_layout_byte:
    db 0x61
.default_stream_translation:
    dd 0x00000100
.stream_list:
    dd STATE_F3BB0_W4
    times 3 db 0
.audio_backend_initial_state:
; Dword storage slots also accessed through byte/word hardware fields
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000002
    dd 0x00002af8
    dd 0x000000d0
    dd 0xffffffff
    dd 0x00000000
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x00000001
    dd 0x00000007
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00002af8
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000001
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000378
    dd 0x0000000c
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_ED27C_W4
    dd STATE_ED27C_W4
    dd 0x00000000
%elif EDITION == 2
.heap_region_sentinel:
    dd STATE_3CD4_W2
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_3CD4_W2
    dd STATE_3CD4_W2
.exit_callbacks:
    dd CODE_23872_W4
    dd CODE_23872_W4
    dd CODE_23872_W4
.sound_music_and_timer_state:
    dd 0xffffffff
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00010000
    dd 0x00000000
.timer_installed_and_exit_registered:
    times 4 db 0
.random_state:
    dd 0x00000001
.saved_fpu_vector_and_selectors:
    dd 0x00000000
    dw 32
    dw 0
.argument_count_and_vector:
    dd 0x00000000
    dd 0x00000000
.stack_selector:
    dw 0
.stack_overflow_message:
    db "Stack Overflow!", 13, 10, 0
.standard_streams:
; Twenty packed 26-byte records: six dwords and one trailing word
    dd 0, 0, 0, 1, 0, 0
    dw 0
    dd 0, 0, 0, 2, 1, 0
    dw 0
    dd 0, 0, 0, 2, 2, 0
    dw 0
    dd 0, 0, 0, 3, 3, 0
    dw 0
    dd 0, 0, 0, 2, 4, 0
    dw 0
; Fifteen inactive stream records
    times 390 db 0
.stream_end_layout_byte:
    db 0x61
.default_stream_translation:
    dd 0x00000100
.stream_list:
    dd STATE_F5C30_W4
    times 3 db 0
.audio_backend_initial_state:
; Dword storage slots also accessed through byte/word hardware fields
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000002
    dd 0x00002af8
    dd 0x000000d0
    dd 0xffffffff
    dd 0x00000000
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x00000001
    dd 0x00000007
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00002af8
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000001
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000378
    dd 0x0000000c
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_EF2FC_W4
    dd STATE_EF2FC_W4
    dd 0x00000000
%elif EDITION == 3
.heap_region_sentinel:
    dd STATE_3DBC_W2
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_3DBC_W2
    dd STATE_3DBC_W2
.exit_callbacks:
    dd CODE_1BC92_W4
    dd CODE_1BC92_W4
    dd CODE_1BC92_W4
.sound_music_and_timer_state:
    dd 0xffffffff
    dd 0x00000000
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00010000
    dd 0x00000000
.timer_installed_and_exit_registered:
    times 4 db 0
.random_state:
    dd 0x00000001
.saved_fpu_vector_and_selectors:
    dd 0x00000000
    dw 32
    dw 0
.argument_count_and_vector:
    dd 0x00000000
    dd 0x00000000
.stack_selector:
    dw 0
.stack_overflow_message:
    db "Stack Overflow!", 13, 10, 0
.standard_streams:
; Twenty packed 26-byte records: six dwords and one trailing word
    dd 0, 0, 0, 1, 0, 0
    dw 0
    dd 0, 0, 0, 2, 1, 0
    dw 0
    dd 0, 0, 0, 2, 2, 0
    dw 0
    dd 0, 0, 0, 3, 3, 0
    dw 0
    dd 0, 0, 0, 2, 4, 0
    dw 0
; Fifteen inactive stream records
    times 390 db 0
.stream_end_layout_byte:
    db 0x61
.default_stream_translation:
    dd 0x00000100
.stream_list:
    dd STATE_F5DDC_W4
    times 3 db 0
.audio_backend_initial_state:
; Dword storage slots also accessed through byte/word hardware fields
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0xffffffff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000002
    dd 0x00002af8
    dd 0x000000d0
    dd 0xffffffff
    dd 0x00000000
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x0000004b
    dd 0x00000001
    dd 0x00000007
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00002af8
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x000000ff
    dd 0x00000000
    dd 0x00000001
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000378
    dd 0x0000000c
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd STATE_EF4A8_W4
    dd STATE_EF4A8_W4
    dd 0x00000000
%endif
