; Data stored in the same order in all four game executables.
; Padding between driver strings includes nonzero bytes.

; Resource filenames and engine diagnostics.
engine_messages:
    db "tables.dat", 0
    db "setup.dat", 0
    db "palette.dat", 0
    db "IPX driver not found", 10, 0
    db "Socket could not be opened", 10, 0
    db "%d - %2d.%1d%1d%% - %s", 0
    db "(%3d.%1d%1dms) ", 0
    db 0xdb, 0
    db 0xdd, 0
    db 10, 0
    db "%d.%1d%1d frames per second", 10, 0
    db "capturxx.pcx", 0
    db "insts.dat", 0
    db "I cannot load insts.dat!", 0
    db ".KSM", 0
    db ".ksm", 0
    db "I cannot load %s.", 0
    db "Can't allocate memory for IPX", 10, 0
    db "alarm.wav", 0
    db "Can't allocate conventional memory.", 10, 0
    db "Vesa not found", 10, 0, 0
    db "SpaceWare (R)", 0
    db "Cannot allocate real memory data packet!", 10, 0
    db "Cannot get real mode data packet", 10, 0
    db "Cannot init driver", 10, 0, 0, 0
    db "rb", 0, 0

; Sound and music driver diagnostics.
audio_messages:
    db "Fx ok.", 0, 0
    db "UltraSound error.", 0, 0, 0
    db "Invalid Sound Fx device.", 0, 0, 0, 0
    db "Invalid VOC file.", 0, 0, 0
    db "Unknown Fx error code.", 0, 0
    db "Music ok.", 0, 0, 0
    db "Music sound card error.", 0
    db "Invalid Music device.", 0, 0, 0
    db "Error playing MIDI file.", 0, 0, 0, 0
    db "TaskMan error.", 0, 0
    db "Could not detect FM chip.", 0, 0, 0
    db "Unknown Music error code.", 0, 0, 0
    db "Sound Blaster ok.", 0, 0, 0
    db "BLASTER evironment variable not set.", 0, 0, 0, 0
    db "Missing Sound Blaster address in BLASTER evironment variable.", 0, 0, 0
    db "Missing Sound Blaster interrupt in BLASTER evironment variable.", 0
    db "Missing Sound Blaster DMA channel in BLASTER evironment variable.", 0
    db " S", "Sound Blaster card type not set.", 0
    db "vir", "Invalid parameter in BLASTER evironment variable.", 0
    db " i", "Sound Blaster card not ready.", 0, 0, 0
    db "No sound playing.", 0
    db "st", "Invalid Sound Blaster Irq.", 0
    db "v", "Mixer not available on selected Sound Blaster card.", 0
    db "Unknown Sound Blaster error code.", 0
    db "ev", "BLASTER", 0
    db 0x25, 0x78, 0
    db 0x72, 0x25, 0x64, 0, 0
    db "Pro AudioSpectrum ok.", 0, 0, 0
    db "MVSOUND.SYS not loaded.", 0
    db "Invalid Pro AudioSpectrum Irq.", 0, 0
    db "Unsupported Pro AudioSpectrum Irq.", 0, 0
    db "No sound playing.", 0, 0, 0
    db "Could not find Pro AudioSpectrum.", 0, 0, 0
    db "Unknown Pro AudioSpectrum error code.", 0, 0, 0
    db "Adlib FX ok.", 0, 0, 0, 0
    db "No free voices available to Adlib FX.", 0, 0, 0
    db "No voice with matching handle found.", 0, 0, 0, 0
    db "Unknown Adlib FX error code.", 0, 0, 0, 0
    db "Sound Source ok.", 0, 0, 0, 0
    db "Could not detect Sound Source.", 0, 0
    db "No sound playing.", 0, 0, 0
    db "Unknown Sound Source error code.", 0, 0, 0, 0
    db 0x73, 0x73, 0x31, 0
    db 0x73, 0x73, 0x32, 0
    db 0x73, 0x73, 0x33, 0
    db 0x73, 0x73, 0x74, 0
    db "Multivoc ok.", 0
    db "Selected sound card is not supported by Multivoc.", 0
    db "Multivoc not installed.", 0
    db "No free voices available to Multivoc.", 0
    db "Out of memory in Multivoc.", 0
    db "No voice with matching handle found.", 0
    db "Unknown Multivoc error code.", 0, 0, 0
    times 2 dq 0x400921f9f01b866e, 0.0625, 7.5
    db "PC FX ok.", 0, 0, 0
    db "No free voices available to PC FX.", 0, 0
    db "No voice with matching handle found.", 0, 0, 0, 0
    db "Unknown PC FX error code.", 0, 0, 0

; UltraSound music constants and diagnostics.
ultrasound_music_data:
    dq 0x3f65555555555556, 2.0
    db "NOAL", 0, 0, 0, 0
    db "Ultrasound music ok.", 0
    db "d);", "Out of memory in GusMidi.", 0
    db "vo", "Out of conventional (640K) memory in GusMidi.", 0
    db " u", "Ultrasound IRQ must be 7 or less.", 0
    db "sy", "ULTRADIR environment variable not set.", 0, 0
    db "Can't find ULTRASND.INI file.", 0
    db " m", "Unknown Ultrasound error code.", 0
    db "e", "ULTRADIR", 0
    db "640", "\midi\", 0
    db "r", "r", 0
    db "in", "%d", 0
    db "s", "%d, %d, %d, %d, %d, %s", 10, 0
    db ".pat", 0, 0, 0, 0
    db "MPUDELAY", 0, 0, 0, 0

; DMA diagnostics.
dma_messages:
    db "DMA channel ok.", 0
    db "DMA channel out of valid range.", 0
    db "Unsupported DMA channel.", 0, 0, 0, 0
    db "Unknown DMA error code.", 0

; UltraSound driver constants and diagnostics.
ultrasound_driver_data:
    dq 0x3f6b4e81b4e81b4e, 2.0, 65536.0
    db "Ok", 0
    db ",", "No more voices available", 0
    db "mid", "Base port not found", 0
    db "Invalid IRQ - run setgus", 0
    db "mid", "Invalid DMA - run setgus", 0
    db "uct", "OS already loaded", 0
    db ");", "Can't unload OS.  Not loaded", 0
    db "(st", "No more memory available on UltraSound card", 0
    db "DMA channel busy (conflict?)", 0
    db "fou", "Too many interrupt handlers", 0
    db "No response from DMA channel", 0
    db "ctO", "UltraSound card not found", 0
    db "nl", "Another program is using the UltraSound card", 0, 0, 0, 0
    db "No more DOS multiplex interrupts", 0
    db " (c", "Timer value must be 1 or 2", 0
    db "r", "Invalid or malformed patch", 0
    db "o", "Old patch, run update program", 0
    db "rd", "DOS error", 0, 0
    db "n", "File not found", 0
    db "m", "Unknown error", 0, 0, 0

; Watcom DOS error text.
dos_errors:
    db "Error 0", 0
    db "No such file or directory", 0
    db "Argument list too big", 0
    db "Exec format error", 0
    db "Bad file number", 0
    db "Not enough memory", 0
    db "Permission denied", 0
    db "File exists", 0
    db "Cross-device link", 0
    db "Invalid argument", 0
    db "File table overflow", 0
    db "Too many open files", 0
    db "No space left on device", 0
    db "Argument too large", 0
    db "Result too large", 0
    db "Resource deadlock would occur", 0
    db "unknown error", 0, 0, 0, 0

; Gravis patch identifiers.
gus_patch_ids:
    db "GF1PATCH110", 0
    db "110", 0
    db "ULTRASND", 0, 0, 0, 0

; Floating-point diagnostics and function names.
floating_point_messages:
    db "Floating-point support not loaded", 13, 10, 0
    db "RATIONAL DOS/4G", 0
    db "acos", 0
    db "asin", 0
    db "sqrt", 0
    db "exp", 0
    db "cosh", 0
    db "sinh", 0
    db "pow", 0
    db "acosh", 0
    db "log2", 0
    db "log", 0
    db "log10", 0
    db "atanh", 0
    db "atan2", 0
    db "ipow", 0
    db "dpowi", 0
    db "cos", 0
    db "sin", 0
    db "tan", 0
    db "y0", 0
    db "y1", 0
    db "yn", 0, 0, 0
    db "Domain error", 0
    db "Argument singularity", 0
    db "Overflow range error", 0
    db "Underflow range error", 0
    db "Total loss of significance", 0
    db "Partial loss of significance", 0
    db " in ", 0, 0, 0
    db "inf", 0
    db "nan", 0

; Watcom character classification table.
character_types:
    db 0                         ; EOF
    times 9 db 1                  ; NUL through HT - 1
    times 5 db 3                  ; HT through CR
    times 18 db 1                 ; SO through US
    db 0x0a                       ; space
    times 15 db 0x0c
    times 10 db 0x38              ; 0 through 9
    times 7 db 0x0c
    times 6 db 0x58               ; A through F
    times 20 db 0x48              ; G through Z
    times 6 db 0x0c
    times 6 db 0x98               ; a through f
    times 20 db 0x88              ; g through z
    times 4 db 0x0c
    db 1                         ; DEL

; Character classification for bytes 0x80 through 0xff.
character_types_extended:
    times 128 db 0

; Alignment, bit masks, and positive infinity.
runtime_data_tail:
    times 3 db 0
    %assign mask 1
    %rep 8
        db mask
        %assign mask mask << 1
    %endrep
    dq 0x7ff0000000000000
    dd 0
