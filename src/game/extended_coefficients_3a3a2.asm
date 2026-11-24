bits 32

; Alignment and two 80-bit polynomial coefficient groups of three and four records.
extended_coefficients_3a3a2:
    nop ; one-byte alignment
%macro extended80 2
    dq %1 ; explicit integer significand
    dw %2 ; sign and biased exponent
%endmacro
    extended80 0xca20ad9ab5e946e9, 0xbffe ; approximately -0.78956112887491259
    extended80 0x83125100b57f6509, 0x4003 ; approximately 16.383943563021536
    extended80 0x803ff8959dacd228, 0xc005 ; approximately -64.124943423745577
    extended80 0x8000000000000000, 0x3fff ; approximately 1
    extended80 0x8eac025b3e7076bb, 0xc004 ; approximately -35.667977739034647
    extended80 0x9c041fd0a933ef60, 0x4007 ; approximately 312.03222091924533
    extended80 0xc05ff4e06c83bb96, 0xc008 ; approximately -769.49932108494875
