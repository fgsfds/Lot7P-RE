bits 32

; Alignment and nine 80-bit polynomial coefficients, consumed at a ten-byte stride.
extended_atan_coefficients:
    nop ; one-byte alignment
%macro extended80 2
    dq %1 ; explicit integer significand
    dw %2 ; sign and biased exponent
%endmacro
    extended80 0xb5d1c7e4c0e6184e, 0x3ffa ; approximately 0.0443895157187
    extended80 0x84c69b0808010b29, 0xbffb ; approximately -0.064831935103029995
    extended80 0x9d46022e6cc5261a, 0x3ffb ; approximately 0.076793686906600003
    extended80 0xba2bb99d0a6b982a, 0xbffb ; approximately -0.0909037114191074
    extended80 0xe38e2727952b0171, 0x3ffb ; approximately 0.11111097898051048
    extended80 0x92492472dd9c68fc, 0xbffc ; approximately -0.14285714102825545
    extended80 0xcccccccc94ebadc1, 0x3ffc ; approximately 0.19999999998729451
    extended80 0xaaaaaaaaaa9781f2, 0xbffd ; approximately -0.33333333333329929
    extended80 0x8000000000000000, 0x3fff ; approximately 1
