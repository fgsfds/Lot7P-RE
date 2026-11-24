bits 32

; Typed initialized-data declarations; selected at assembly time.
game_diagnostic_literals:
%if EDITION == 0
.startup_flags:
    db 0x1, 0x1, 0x1, 0x0
.text_4:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_26:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_48:
    db "SoundBlaster", 0
.text_55:
    db "Pro AudioSpectrum", 0
.text_67:
    db "Adlib", 0
.text_6d:
    db "General Midi", 0
.text_7a:
    db "WaveBlaster", 0
.text_86:
    db "Gravis UltraSound", 0
.text_98:
    db "Disney Sound Source", 0
.text_ac:
    db "PC speaker", 0
.text_b7:
    db "None", 0
.text_bc:
    db 0
.text_bd:
    db "after_sound_routine & main = %8X %8X", 10, 0
.text_e3:
    db "after_pre_alloc & main = %8X %8X", 10, 0
.text_105:
    db "after_pre_alloc_free & main = %8X %8X ", 10, 0
.text_12d:
    db "after_pre_alloc & main = %8X %8X", 10, 0
.text_14f:
    db "after_cache & main = %8X %8X", 10, 0
.text_16d:
    db "after_pre_alloc_free & main = %8X %8X ", 10, 0
.text_195:
    db "Memory not enough for fit all voices ! Some Voices will not load.", 0
.text_1d7:
    db "Free memory too low ! You will get a slower speed and lost some voices.", 0
.text_21f:
    db "Free memory too low ! You will get a slower game.", 0
%elif EDITION == 1
.startup_flags:
    db 0x1, 0x1, 0x1, 0x0
.text_4:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_26:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_48:
    db "SoundBlaster", 0
.text_55:
    db "Pro AudioSpectrum", 0
.text_67:
    db "Adlib", 0
.text_6d:
    db "General Midi", 0
.text_7a:
    db "WaveBlaster", 0
.text_86:
    db "Gravis UltraSound", 0
.text_98:
    db "Disney Sound Source", 0
.text_ac:
    db "PC speaker", 0
.text_b7:
    db "None", 0
.text_bc:
    db 0
.text_bd:
    db "after_sound_routine & main = %8X %8X", 10, 0
.text_e3:
    db "after_pre_alloc & main = %8X %8X", 10, 0
.text_105:
    db "after_pre_alloc_free & main = %8X %8X ", 10, 0
.text_12d:
    db "after_pre_alloc & main = %8X %8X", 10, 0
.text_14f:
    db "after_cache & main = %8X %8X", 10, 0
.text_16d:
    db "after_pre_alloc_free & main = %8X %8X ", 10, 0
.text_195:
    db "Memory not enough for fit all voices ! Some", 9, "Voices will not", 9, "load.", 0
.text_1d7:
    db "Free memory", 9, "too low", 9, "! You will get a slower", 9, "speed and lost some voices.", 0
.text_21f:
    db "Free memory", 9, "too low", 9, "! You will get a slower", 9, "game.", 0
.text_251:
    db "[SFX:%d MUS:%d r:%d i:%d v:%d,%d]", 0
.text_273:
    db "[l:%d m:%d t:%d]", 0
%elif EDITION == 2
.startup_flags:
    db 0x1, 0x1, 0x1, 0x0
.text_4:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_26:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_48:
    db "SoundBlaster", 0
.text_55:
    db "Pro AudioSpectrum", 0
.text_67:
    db "Adlib", 0
.text_6d:
    db "General Midi", 0
.text_7a:
    db "WaveBlaster", 0
.text_86:
    db "Gravis UltraSound", 0
.text_98:
    db "Disney Sound Source", 0
.text_ac:
    db "PC speaker", 0
.text_b7:
    db "None", 0
.text_bc:
    db 0
.text_bd:
    db "Memory not enough for fit all voices ! Some Voices will not load.", 0
.text_ff:
    db "Free memory too low ! You will get a slower speed and lost some voices.", 0
.text_147:
    db "Free memory too low ! You will get a slower game.", 0
%elif EDITION == 3
.startup_flags:
    db 0x1, 0x1, 0x1, 0x0
.text_4:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_26:
    db 10, "Sorry ! missing [LVART000.DAT] !", 0
.text_48:
    db "SoundBlaster", 0
.text_55:
    db "Pro AudioSpectrum", 0
.text_67:
    db "Adlib", 0
.text_6d:
    db "General Midi", 0
.text_7a:
    db "WaveBlaster", 0
.text_86:
    db "Gravis UltraSound", 0
.text_98:
    db "Disney Sound Source", 0
.text_ac:
    db "PC speaker", 0
.text_b7:
    db "None", 0
.text_bc:
    db 0
.text_bd:
    db "Memory not enough for fit all voices ! Some Voices will not load.", 0
.text_ff:
    db "Free memory too low ! You will get a slower speed and lost some voices.", 0
.text_147:
    db "Free memory too low ! You will get a slower game.", 0
.text_179:
    db "[SFX:%d MUS:%d r:%d i:%d v:%d,%d]", 0
.text_19b:
    db "[l:%d m:%d t:%d]", 0
%endif
