; Shared initialized data in the sound-driver region.
sound_driver_defaults:
    dd 0, 0xff, 1, 0x100, 1, 16, 0, 0x80808080
    times 28 db 0
    db 1
    times 11 db 0
    dw 0xfff, 0, 1, 0, 8
    times 26 db 0
    db 1
    times 31 db 0
    db 0xff
    times 11 db 0

device_order:
    dd 3, 1, 4, 2, 5, 6, 9, 7, 10, 8, 11, 12, 15, 13, 16, 14, 17

operator_offsets:
    %assign bank 0
    %rep 3
        %assign operator 0
        %rep 6
            db bank * 8 + operator
            %assign operator operator + 1
        %endrep
        %assign bank bank + 1
    %endrep
    dw 0

frequency_numbers:
    dd 343, 363, 385, 408, 432, 458, 485, 514, 544, 577, 611, 647

    times 0x5d0 db 0
    %assign block 0
    %rep 8
        dd block << 10
        %assign block block + 1
    %endrep
    times 0x24 db 0
    dd 0x388, 0x388
    times 8 db 0
    db "ULTRAMID.INI", 0
    times 0x57 db 0
    dd 0xff
    times 0xc db 0
    dd 0x330, 500
    times 0x3c db 0
