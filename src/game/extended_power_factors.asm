bits 32

; Alignment and four extended-precision factors: 2^(1/16), 2^(1/8), 2^(1/4), 2^(1/2).
extended_power_factors:
    nop ; one-byte alignment
%macro extended80 2
    dq %1 ; explicit integer significand
    dw %2 ; sign and biased exponent
%endmacro
    extended80 0x85aac367cc487b15, 0x3fff ; approximately 1.0442737824274138
    extended80 0x8b95c1e3ea8bd6e7, 0x3fff ; approximately 1.0905077326652577
    extended80 0x9837f0518db8a96f, 0x3fff ; approximately 1.189207115002721
    extended80 0xb504f333f9de6484, 0x3fff ; approximately 1.4142135623730951
