bits 32

; Typed initialized-data declarations; selected at assembly time.
game_initialized_state_tables:
%if EDITION == 0
.display_accumulators_and_limit:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000005d
.record_offsets:
%assign record 0
%rep 9
    dd record*28
%assign record record+1
%endrep
    dd 255
.interface_word_state:
    dw 0
    dw 0
    dw 7
    dw 8
    dw 0
    dw 0
.audio_device_name_pointers:
    dd STATE_48_W2
    dd STATE_55_W2
    dd STATE_67_W2
    dd STATE_6D_W2
    dd STATE_7A_W2
    dd STATE_86_W2
    dd STATE_98_W2
    dd STATE_AC_W2
    dd STATE_B7_W2
.interface_dword_state:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
.interface_limit_and_packed_flags:
    dw 40
    dw 0
    db 0x0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_game_word_table:
; 25 word entries consumed through two-byte indexed loads
    dw 0
    dw 101
    dw 117
    dw 143
    dw 132
    dw 166
    dw 136
    dw 77
    dw 77
    dw 77
    dw 77
    dw 65
    dw 65
    dw 0
    dw 0
    dw 0
    dw 0
    dw 140
    dw 153
    dw 147
    dw 67
    dw 93
    dw 68
    dw 152
    dw 92
.game_word_state_a:
    dw 0
    dw 100
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 1
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_tile_number_table:
    dw 0
    dw 1160
    dw 1150
    dw 1140
    dw 1130
    dw 1120
    dw 1110
    dw 1170
    dw 1183
    dw 1194
    dw 1205
    dw 1216
    dw 1244
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1100
    dw 1040
    dw 1060
    dw 1030
    dw 1070
    dw 1080
    dw 1050
    dw 0
    dw 0
.game_word_state_b:
    dw 0
    dw 2
    dw 0
.game_dword_flag:
    dd 0x00000000
.game_word_state_c:
    dw 0
    dw 0
    dw 0
    dw 1
    dw 1
    dw 1
    dw 0
    dw 0
    dw 529
    dw 136
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.five_byte_game_records:
; 35 packed records; consumers index with record*5 and byte field offsets
%macro game_record 5
    db %1, %2, %3, %4, %5
%endmacro
    game_record 111, 1, 1, 1, 9 ; record 0
    game_record 111, 2, 3, 0, 9 ; record 1
    game_record 121, 3, 4, 5, 11 ; record 2
    game_record 131, 4, 5, 0, 9 ; record 3
    game_record 211, 5, 6, 7, 1 ; record 4
    game_record 221, 6, 7, 0, 12 ; record 5
    game_record 231, 7, 8, 0, 11 ; record 6
    game_record 112, 8, 0, 0, 13 ; record 7
    game_record 122, 9, 10, 0, 16 ; record 8
    game_record 132, 10, 0, 0, 13 ; record 9
    game_record 142, 11, 0, 0, 1 ; record 10
    game_record 152, 12, 0, 0, 16 ; record 11
    game_record 113, 13, 0, 0, 6 ; record 12
    game_record 123, 14, 0, 0, 17 ; record 13
    game_record 133, 15, 16, 0, 6 ; record 14
    game_record 143, 16, 17, 0, 17 ; record 15
    game_record 153, 17, 0, 0, 6 ; record 16
    game_record 114, 18, 0, 0, 10 ; record 17
    game_record 214, 19, 0, 0, 14 ; record 18
    game_record 115, 20, 21, 0, 1 ; record 19
    game_record 125, 22, 0, 0, 9 ; record 20
    game_record 135, 21, 0, 0, 1 ; record 21
    game_record 145, 23, 0, 0, 9 ; record 22
    game_record 155, 24, 0, 0, 6 ; record 23
    game_record 165, 25, 0, 0, 9 ; record 24
    game_record 116, 26, 27, 0, 7 ; record 25
    game_record 126, 27, 28, 0, 11 ; record 26
    game_record 136, 29, 0, 0, 7 ; record 27
    game_record 146, 29, 30, 0, 17 ; record 28
    game_record 216, 30, 31, 0, 6 ; record 29
    game_record 226, 31, 32, 0, 7 ; record 30
    game_record 236, 32, 0, 0, 11 ; record 31
    game_record 246, 33, 0, 0, 6 ; record 32
    game_record 117, 99, 99, 99, 4 ; record 33
    game_record 117, 99, 99, 99, 4 ; record 34
.saved_game_word_state:
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.actor_word_state:
    dw 0
    dw 0
.campaign_state_flag:
    dd 0x00000000
%elif EDITION == 1
.display_accumulators_and_limit:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000064
.record_offsets:
%assign record 0
%rep 9
    dd record*28
%assign record record+1
%endrep
    dd 255
.interface_word_state:
    dw 0
    dw 0
    dw 7
    dw 8
    dw 0
    dw 0
.audio_device_name_pointers:
    dd STATE_48_W2
    dd STATE_55_W2
    dd STATE_67_W2
    dd STATE_6D_W2
    dd STATE_7A_W2
    dd STATE_86_W2
    dd STATE_98_W2
    dd STATE_AC_W2
    dd STATE_B7_W2
.interface_dword_state:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
.interface_limit_and_packed_flags:
    dw 40
    dw 0
    db 0x0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_game_word_table:
; 25 word entries consumed through two-byte indexed loads
    dw 0
    dw 101
    dw 117
    dw 143
    dw 132
    dw 166
    dw 136
    dw 77
    dw 77
    dw 77
    dw 77
    dw 65
    dw 65
    dw 0
    dw 0
    dw 0
    dw 0
    dw 140
    dw 153
    dw 147
    dw 67
    dw 93
    dw 68
    dw 152
    dw 92
.game_word_state_a:
    dw 0
    dw 100
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 1
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_tile_number_table:
    dw 0
    dw 1160
    dw 1150
    dw 1140
    dw 1130
    dw 1120
    dw 1110
    dw 1170
    dw 1183
    dw 1194
    dw 1205
    dw 1216
    dw 1244
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1100
    dw 1040
    dw 1060
    dw 1030
    dw 1070
    dw 1080
    dw 1050
    dw 0
    dw 0
.game_word_state_b:
    dw 0
    dw 2
    dw 0
.game_dword_flag:
    dd 0x00000000
.game_word_state_c:
    dw 0
    dw 0
    dw 0
    dw 1
    dw 1
    dw 1
    dw 0
    dw 0
    dw 529
    dw 136
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.five_byte_game_records:
; 35 packed records; consumers index with record*5 and byte field offsets
%macro game_record 5
    db %1, %2, %3, %4, %5
%endmacro
    game_record 111, 1, 1, 1, 9 ; record 0
    game_record 111, 2, 3, 0, 9 ; record 1
    game_record 121, 3, 4, 5, 11 ; record 2
    game_record 131, 4, 5, 0, 9 ; record 3
    game_record 211, 5, 6, 7, 1 ; record 4
    game_record 221, 6, 7, 0, 12 ; record 5
    game_record 231, 7, 8, 0, 11 ; record 6
    game_record 112, 8, 0, 0, 13 ; record 7
    game_record 122, 9, 10, 0, 16 ; record 8
    game_record 132, 10, 0, 0, 13 ; record 9
    game_record 142, 11, 0, 0, 1 ; record 10
    game_record 152, 12, 0, 0, 16 ; record 11
    game_record 113, 13, 0, 0, 6 ; record 12
    game_record 123, 14, 0, 0, 17 ; record 13
    game_record 133, 15, 16, 0, 6 ; record 14
    game_record 143, 16, 17, 0, 17 ; record 15
    game_record 153, 17, 0, 0, 6 ; record 16
    game_record 114, 18, 0, 0, 10 ; record 17
    game_record 214, 19, 0, 0, 14 ; record 18
    game_record 115, 20, 21, 0, 1 ; record 19
    game_record 125, 22, 0, 0, 9 ; record 20
    game_record 135, 21, 0, 0, 1 ; record 21
    game_record 145, 23, 0, 0, 9 ; record 22
    game_record 155, 24, 0, 0, 6 ; record 23
    game_record 165, 25, 0, 0, 9 ; record 24
    game_record 116, 26, 27, 0, 7 ; record 25
    game_record 126, 27, 28, 0, 11 ; record 26
    game_record 136, 29, 0, 0, 7 ; record 27
    game_record 146, 29, 30, 0, 17 ; record 28
    game_record 216, 30, 31, 0, 6 ; record 29
    game_record 226, 31, 32, 0, 7 ; record 30
    game_record 236, 32, 0, 0, 11 ; record 31
    game_record 246, 33, 0, 0, 6 ; record 32
    game_record 117, 99, 99, 99, 4 ; record 33
    game_record 117, 99, 99, 99, 4 ; record 34
.saved_game_word_state:
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.actor_word_state:
    dw 0
    dw 0
.prologue_configuration_defaults:
    dw 1
    dw 1
    dw 0
    dw 1
    dw 0
    dw 1
    dw 0
    dw 17
    dw 0
    db 0x2
    times 29 db 0
%elif EDITION == 2
.display_accumulators_and_limit:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x0000005d
.record_offsets:
%assign record 0
%rep 9
    dd record*28
%assign record record+1
%endrep
    dd 255
.interface_word_state:
    dw 0
    dw 0
    dw 7
    dw 8
    dw 0
    dw 0
.audio_device_name_pointers:
    dd STATE_48_W2
    dd STATE_55_W2
    dd STATE_67_W2
    dd STATE_6D_W2
    dd STATE_7A_W2
    dd STATE_86_W2
    dd STATE_98_W2
    dd STATE_AC_W2
    dd STATE_B7_W2
.interface_dword_state:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
.interface_limit_and_packed_flags:
    dw 40
    dw 0
    db 0x0
    dw 0
    dw 0
.patched_interface_word:
    dw 1
    dw 0
    dw 0
.indexed_game_word_table:
; 25 word entries consumed through two-byte indexed loads
    dw 0
    dw 101
    dw 117
    dw 143
    dw 132
    dw 166
    dw 136
    dw 77
    dw 77
    dw 77
    dw 77
    dw 65
    dw 65
    dw 0
    dw 0
    dw 0
    dw 0
    dw 140
    dw 153
    dw 147
    dw 67
    dw 93
    dw 68
    dw 152
    dw 92
.game_word_state_a:
    dw 0
    dw 100
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 1
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_tile_number_table:
    dw 0
    dw 1160
    dw 1150
    dw 1140
    dw 1130
    dw 1120
    dw 1110
    dw 1170
    dw 1183
    dw 1194
    dw 1205
    dw 1216
    dw 1244
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1100
    dw 1040
    dw 1060
    dw 1030
    dw 1070
    dw 1080
    dw 1050
    dw 0
    dw 0
.game_word_state_b:
    dw 0
    dw 2
    dw 0
.game_dword_flag:
    dd 0x00000000
.game_word_state_c:
    dw 0
    dw 0
    dw 0
    dw 1
    dw 1
    dw 1
    dw 0
    dw 0
    dw 529
    dw 136
    dw 0
    dw 0
    dw 1
    dw 0
    dw 0
    dw 0
.five_byte_game_records:
; 35 packed records; consumers index with record*5 and byte field offsets
%macro game_record 5
    db %1, %2, %3, %4, %5
%endmacro
    game_record 111, 1, 1, 1, 9 ; record 0
    game_record 111, 2, 3, 0, 9 ; record 1
    game_record 121, 3, 4, 5, 11 ; record 2
    game_record 131, 4, 5, 0, 9 ; record 3
    game_record 211, 5, 6, 7, 1 ; record 4
    game_record 221, 6, 7, 0, 12 ; record 5
    game_record 231, 7, 8, 0, 11 ; record 6
    game_record 112, 8, 0, 0, 13 ; record 7
    game_record 122, 9, 10, 0, 16 ; record 8
    game_record 132, 10, 0, 0, 13 ; record 9
    game_record 142, 11, 0, 0, 1 ; record 10
    game_record 152, 12, 0, 0, 16 ; record 11
    game_record 113, 13, 0, 0, 6 ; record 12
    game_record 123, 14, 0, 0, 17 ; record 13
    game_record 133, 15, 16, 0, 6 ; record 14
    game_record 143, 16, 17, 0, 17 ; record 15
    game_record 153, 17, 0, 0, 6 ; record 16
    game_record 114, 18, 0, 0, 10 ; record 17
    game_record 214, 19, 0, 0, 14 ; record 18
    game_record 115, 20, 21, 0, 1 ; record 19
    game_record 125, 22, 0, 0, 9 ; record 20
    game_record 135, 22, 0, 0, 1 ; record 21
    game_record 145, 23, 0, 0, 9 ; record 22
    game_record 155, 24, 0, 0, 6 ; record 23
    game_record 165, 25, 0, 0, 9 ; record 24
    game_record 116, 26, 27, 0, 7 ; record 25
    game_record 126, 27, 28, 0, 11 ; record 26
    game_record 136, 29, 0, 0, 7 ; record 27
    game_record 146, 29, 30, 0, 17 ; record 28
    game_record 216, 30, 31, 0, 6 ; record 29
    game_record 226, 31, 32, 0, 7 ; record 30
    game_record 236, 32, 0, 0, 11 ; record 31
    game_record 246, 33, 0, 0, 6 ; record 32
    game_record 117, 99, 99, 99, 4 ; record 33
    game_record 117, 99, 99, 99, 4 ; record 34
.saved_game_word_state:
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.patched_numeric_code_words:
; 1,872 dword numeric constants below one million; purpose remains unconfirmed
%include "data/patched_numeric_code_words.inc"
.actor_word_state:
    dw 0
    dw 0
.campaign_state_flag:
    dd 0x00000000
.patched_display_mode_and_video_address:
    dd 0x00000000
    dd 0x000b8000
.patched_message_cells:
; VGA character/attribute cells; the drawing loop copies 80 columns by eight rows
; The original asset retains 82 additional cells after those visible rows
%macro vga_text 2
%strlen %%length %2
%assign %%index 1
%rep %%length
%substr %%character %2 %%index
    db %%character, %1
%assign %%index %%index+1
%endrep
%endmacro
%macro vga_run 3
    times %1 db %2, %3
%endmacro
; Cell row 0
    vga_run 33, 0x20, 0x4c
    vga_text 0x4c, "M E S S A G E                                  "
; Cell row 1
    vga_text 0x77, " "
    vga_run 1, 0xda, 0x7f
    vga_run 76, 0xc4, 0x7f
    vga_run 1, 0xbf, 0x78
    vga_text 0x77, " "
; Cell row 2
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x78, " "
    vga_run 13, 0x20, 0x77
    vga_run 1, 0xb3, 0x77
    vga_run 7, 0x20, 0x77
    vga_text 0x7e, "Legend  of  Seven  Paladins "
    vga_text 0x79, "3D"
    vga_run 24, 0x20, 0x77
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 3
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xda, 0x74
    vga_run 72, 0xc4, 0x74
    vga_run 1, 0xbf, 0x7c
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 4
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x74
    vga_run 72, 0x20, 0x74
    vga_run 1, 0xb3, 0x7c
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 5
    vga_text 0x7f, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xc0, 0x74
    vga_run 72, 0xc4, 0x7c
    vga_run 1, 0xd9, 0x7c
    vga_text 0x78, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 6
    vga_text 0x7f, " "
    vga_run 1, 0xb3, 0x7f
    vga_run 27, 0x20, 0x74
    vga_text 0x78, "A"
    vga_text 0x74, " "
    vga_text 0x78, "c c e n d    I n c ."
    vga_run 27, 0x20, 0x74
    vga_run 1, 0xb3, 0x78
    vga_text 0x78, " "
; Cell row 7
    vga_text 0x7f, " "
    vga_run 1, 0xc0, 0x7f
    vga_run 76, 0xc4, 0x78
    vga_run 1, 0xd9, 0x78
    vga_text 0x78, " "
; Cell row 8
    vga_text 0x00, " "
    vga_run 79, 0xdb, 0x00
; Cell row 9
    vga_text 0x0f, "  "
    times 2 db 0
%elif EDITION == 3
.display_accumulators_and_limit:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
    dd 0x00000064
.record_offsets:
%assign record 0
%rep 9
    dd record*28
%assign record record+1
%endrep
    dd 255
.interface_word_state:
    dw 0
    dw 0
    dw 7
    dw 8
    dw 0
    dw 0
.audio_device_name_pointers:
    dd STATE_48_W2
    dd STATE_55_W2
    dd STATE_67_W2
    dd STATE_6D_W2
    dd STATE_7A_W2
    dd STATE_86_W2
    dd STATE_98_W2
    dd STATE_AC_W2
    dd STATE_B7_W2
.interface_dword_state:
    dd 0x00000000
    dd 0x00000000
    dd 0x00000000
.interface_limit_and_packed_flags:
    dw 40
    dw 0
    db 0x0
    dw 0
    dw 0
.patched_interface_word:
    dw 1
    dw 0
    dw 0
.indexed_game_word_table:
; 25 word entries consumed through two-byte indexed loads
    dw 0
    dw 101
    dw 117
    dw 143
    dw 132
    dw 166
    dw 136
    dw 77
    dw 77
    dw 77
    dw 77
    dw 65
    dw 65
    dw 0
    dw 0
    dw 0
    dw 0
    dw 140
    dw 153
    dw 147
    dw 67
    dw 93
    dw 68
    dw 152
    dw 92
.game_word_state_a:
    dw 0
    dw 100
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 1
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.indexed_tile_number_table:
    dw 0
    dw 1160
    dw 1150
    dw 1140
    dw 1130
    dw 1120
    dw 1110
    dw 1170
    dw 1183
    dw 1194
    dw 1205
    dw 1216
    dw 1244
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1090
    dw 1100
    dw 1040
    dw 1060
    dw 1030
    dw 1070
    dw 1080
    dw 1050
    dw 0
    dw 0
.game_word_state_b:
    dw 0
    dw 2
    dw 0
.game_dword_flag:
    dd 0x00000000
.game_word_state_c:
    dw 0
    dw 0
    dw 0
    dw 1
    dw 1
    dw 1
    dw 0
    dw 0
    dw 529
    dw 136
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.five_byte_game_records:
; 35 packed records; consumers index with record*5 and byte field offsets
%macro game_record 5
    db %1, %2, %3, %4, %5
%endmacro
    game_record 111, 1, 1, 1, 9 ; record 0
    game_record 111, 2, 3, 0, 9 ; record 1
    game_record 121, 3, 4, 5, 11 ; record 2
    game_record 131, 4, 5, 0, 9 ; record 3
    game_record 211, 5, 6, 7, 1 ; record 4
    game_record 221, 6, 7, 0, 12 ; record 5
    game_record 231, 7, 8, 0, 11 ; record 6
    game_record 112, 8, 0, 0, 13 ; record 7
    game_record 122, 9, 10, 0, 16 ; record 8
    game_record 132, 10, 0, 0, 13 ; record 9
    game_record 142, 11, 0, 0, 1 ; record 10
    game_record 152, 12, 0, 0, 16 ; record 11
    game_record 113, 13, 0, 0, 6 ; record 12
    game_record 123, 14, 0, 0, 17 ; record 13
    game_record 133, 15, 16, 0, 6 ; record 14
    game_record 143, 16, 17, 0, 17 ; record 15
    game_record 153, 17, 0, 0, 6 ; record 16
    game_record 114, 18, 0, 0, 10 ; record 17
    game_record 214, 19, 0, 0, 14 ; record 18
    game_record 115, 20, 21, 0, 1 ; record 19
    game_record 125, 22, 0, 0, 9 ; record 20
    game_record 135, 22, 0, 0, 1 ; record 21
    game_record 145, 23, 0, 0, 9 ; record 22
    game_record 155, 24, 0, 0, 6 ; record 23
    game_record 165, 25, 0, 0, 9 ; record 24
    game_record 116, 26, 27, 0, 7 ; record 25
    game_record 126, 27, 28, 0, 11 ; record 26
    game_record 136, 29, 0, 0, 7 ; record 27
    game_record 146, 29, 30, 0, 17 ; record 28
    game_record 216, 30, 31, 0, 6 ; record 29
    game_record 226, 31, 32, 0, 7 ; record 30
    game_record 236, 32, 0, 0, 11 ; record 31
    game_record 246, 33, 0, 0, 6 ; record 32
    game_record 117, 99, 99, 99, 4 ; record 33
    game_record 117, 99, 99, 99, 4 ; record 34
.saved_game_word_state:
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
    dw 0
.patched_numeric_code_words:
; 1,872 dword numeric constants below one million; purpose remains unconfirmed
%include "data/patched_numeric_code_words.inc"
.actor_word_state:
    dw 0
    dw 0
.prologue_configuration_defaults:
    dw 1
    dw 1
    dw 0
    dw 1
    dw 0
    dw 1
    dw 0
    dw 17
    dw 0
    db 0x2
    times 29 db 0
.patched_display_mode_and_video_address:
    dd 0x00000000
    dd 0x000b8000
.patched_message_cells:
; VGA character/attribute cells; the drawing loop copies 80 columns by eight rows
; The original asset retains 82 additional cells after those visible rows
%macro vga_text 2
%strlen %%length %2
%assign %%index 1
%rep %%length
%substr %%character %2 %%index
    db %%character, %1
%assign %%index %%index+1
%endrep
%endmacro
%macro vga_run 3
    times %1 db %2, %3
%endmacro
; Cell row 0
    vga_run 33, 0x20, 0x4c
    vga_text 0x4c, "M E S S A G E                                  "
; Cell row 1
    vga_text 0x77, " "
    vga_run 1, 0xda, 0x7f
    vga_run 76, 0xc4, 0x7f
    vga_run 1, 0xbf, 0x78
    vga_text 0x77, " "
; Cell row 2
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x78, " "
    vga_run 13, 0x20, 0x77
    vga_run 1, 0xb3, 0x77
    vga_run 7, 0x20, 0x77
    vga_text 0x7e, "Legend  of  Seven  Paladins "
    vga_text 0x79, "3D"
    vga_run 24, 0x20, 0x77
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 3
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xda, 0x74
    vga_run 72, 0xc4, 0x74
    vga_run 1, 0xbf, 0x7c
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 4
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x74
    vga_run 72, 0x20, 0x74
    vga_run 1, 0xb3, 0x7c
    vga_text 0x77, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 5
    vga_text 0x7f, " "
    vga_run 1, 0xb3, 0x7f
    vga_text 0x77, " "
    vga_run 1, 0xc0, 0x74
    vga_run 72, 0xc4, 0x7c
    vga_run 1, 0xd9, 0x7c
    vga_text 0x78, " "
    vga_run 1, 0xb3, 0x78
    vga_text 0x77, " "
; Cell row 6
    vga_text 0x7f, " "
    vga_run 1, 0xb3, 0x7f
    vga_run 27, 0x20, 0x74
    vga_text 0x78, "A"
    vga_text 0x74, " "
    vga_text 0x78, "c c e n d    I n c ."
    vga_run 27, 0x20, 0x74
    vga_run 1, 0xb3, 0x78
    vga_text 0x78, " "
; Cell row 7
    vga_text 0x7f, " "
    vga_run 1, 0xc0, 0x7f
    vga_run 76, 0xc4, 0x78
    vga_run 1, 0xd9, 0x78
    vga_text 0x78, " "
; Cell row 8
    vga_text 0x00, " "
    vga_run 79, 0xdb, 0x00
; Cell row 9
    vga_text 0x0f, "  "
    times 2 db 0
%endif
