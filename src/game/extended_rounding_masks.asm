bits 32

; Thirty-two low-mantissa masks indexed by the retained-bit count.
extended_rounding_masks:
%assign shift 0
%rep 32
    dd 0x7fffffff >> shift
%assign shift shift+1
%endrep
