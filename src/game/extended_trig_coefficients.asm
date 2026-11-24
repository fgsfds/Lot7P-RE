bits 32

; Alignment, sine/cosine polynomial coefficient sets, and nine coefficient-start indexes.
extended_trig_coefficients:
    nop ; one-byte alignment
%macro extended80 2
    dq %1 ; explicit integer significand
    dw %2 ; sign and biased exponent
%endmacro
; Sine coefficients, highest power first
    extended80 0xca963b81856a5359, 0x3fce ; approximately 2.8114572543455206e-15
    extended80 0xd73f9f399dc0f88f, 0xbfd6 ; approximately -7.6471637318198164e-13
    extended80 0xb092309d43684be5, 0x3fde ; approximately 1.6059043836821613e-10
    extended80 0xd7322b3faa271c7f, 0xbfe5 ; approximately -2.505210838544172e-08
    extended80 0xb8ef1d2ab6399c7d, 0x3fec ; approximately 2.7557319223985893e-06
    extended80 0xd00d00d00d00d00c, 0xbff2 ; approximately -0.00019841269841269841
    extended80 0x8888888888888888, 0x3ff8 ; approximately 0.0083333333333333332
    extended80 0xaaaaaaaaaaaaaaaa, 0xbffc ; approximately -0.16666666666666666
    extended80 0x8000000000000000, 0x3fff ; approximately 1
; Cosine coefficients, highest power first
    extended80 0xd73f9f399dc0f88f, 0x3fd2 ; approximately 4.7794773323873853e-14
    extended80 0xc9cba54603e4e905, 0xbfda ; approximately -1.1470745597729725e-11
    extended80 0x8f76c77fc6c4bdaa, 0x3fe2 ; approximately 2.08767569878681e-09
    extended80 0x93f27dbbc4fae397, 0xbfe9 ; approximately -2.7557319223985888e-07
    extended80 0xd00d00d00d00d00d, 0x3fef ; approximately 2.4801587301587302e-05
    extended80 0xb60b60b60b60b60b, 0xbff5 ; approximately -0.0013888888888888889
    extended80 0xaaaaaaaaaaaaaaaa, 0x3ffa ; approximately 0.041666666666666664
    extended80 0x8000000000000000, 0xbffe ; approximately -0.5
    extended80 0x8000000000000000, 0x3fff ; approximately 1
.coefficient_start_indexes:
    dw 0, 1, 2, 3, 4, 4, 5, 5, 6
