bits 32

; Typed initialized-data declarations; selected at assembly time.
runtime_binary64_constants:
%if EDITION == 0
; Six math-error message pointers
    dd STATE_140C_W2
    dd STATE_1419_W2
    dd STATE_142E_W2
    dd STATE_1443_W2
    dd STATE_1459_W2
    dd STATE_1474_W2
.binary64_limits:
    dq 0x7ff0000000000000 ; +infinity
    dq 0xfff0000000000000 ; -infinity
    dq 0x7fefffffffffffff ; maximum finite positive binary64
    dq 0xffefffffffffffff ; maximum finite negative magnitude
.decimal_scaling_records:
; Ten-byte records consumed as a word exponent and binary64 factor
    dw 216
    dq 0x6cc734e940c6f9c6 ; 10^216
    dw 108
    dq 0x565b403dcc834e12 ; 10^108
    dw 54
    dq 0x4b24e1878814c9ce ; 10^54
    dw 27
    dq 0x4589d971e4fe8402 ; 10^27
    dw 14
    dq 0x42d6bcc41e900000 ; 10^14
    dw 8
    dq 0x4197d78400000000 ; 10^8
    dw 4
    dq 0x40c3880000000000 ; 10^4
    dw 1
    dq 0x4024000000000000 ; 10^1
%elif EDITION == 1
; Six math-error message pointers
    dd STATE_137C_W2
    dd STATE_1389_W2
    dd STATE_139E_W2
    dd STATE_13B3_W2
    dd STATE_13C9_W2
    dd STATE_13E4_W2
.binary64_limits:
    dq 0x7ff0000000000000 ; +infinity
    dq 0xfff0000000000000 ; -infinity
    dq 0x7fefffffffffffff ; maximum finite positive binary64
    dq 0xffefffffffffffff ; maximum finite negative magnitude
.decimal_scaling_records:
; Ten-byte records consumed as a word exponent and binary64 factor
    dw 216
    dq 0x6cc734e940c6f9c6 ; 10^216
    dw 108
    dq 0x565b403dcc834e12 ; 10^108
    dw 54
    dq 0x4b24e1878814c9ce ; 10^54
    dw 27
    dq 0x4589d971e4fe8402 ; 10^27
    dw 14
    dq 0x42d6bcc41e900000 ; 10^14
    dw 8
    dq 0x4197d78400000000 ; 10^8
    dw 4
    dq 0x40c3880000000000 ; 10^4
    dw 1
    dq 0x4024000000000000 ; 10^1
%elif EDITION == 2
; Six math-error message pointers
    dd STATE_11CC_W2
    dd STATE_11D9_W2
    dd STATE_11EE_W2
    dd STATE_1203_W2
    dd STATE_1219_W2
    dd STATE_1234_W2
.binary64_limits:
    dq 0x7ff0000000000000 ; +infinity
    dq 0xfff0000000000000 ; -infinity
    dq 0x7fefffffffffffff ; maximum finite positive binary64
    dq 0xffefffffffffffff ; maximum finite negative magnitude
.decimal_scaling_records:
; Ten-byte records consumed as a word exponent and binary64 factor
    dw 216
    dq 0x6cc734e940c6f9c6 ; 10^216
    dw 108
    dq 0x565b403dcc834e12 ; 10^108
    dw 54
    dq 0x4b24e1878814c9ce ; 10^54
    dw 27
    dq 0x4589d971e4fe8402 ; 10^27
    dw 14
    dq 0x42d6bcc41e900000 ; 10^14
    dw 8
    dq 0x4197d78400000000 ; 10^8
    dw 4
    dq 0x40c3880000000000 ; 10^4
    dw 1
    dq 0x4024000000000000 ; 10^1
%elif EDITION == 3
; Six math-error message pointers
    dd STATE_1288_W2
    dd STATE_1295_W2
    dd STATE_12AA_W2
    dd STATE_12BF_W2
    dd STATE_12D5_W2
    dd STATE_12F0_W2
.binary64_limits:
    dq 0x7ff0000000000000 ; +infinity
    dq 0xfff0000000000000 ; -infinity
    dq 0x7fefffffffffffff ; maximum finite positive binary64
    dq 0xffefffffffffffff ; maximum finite negative magnitude
.decimal_scaling_records:
; Ten-byte records consumed as a word exponent and binary64 factor
    dw 216
    dq 0x6cc734e940c6f9c6 ; 10^216
    dw 108
    dq 0x565b403dcc834e12 ; 10^108
    dw 54
    dq 0x4b24e1878814c9ce ; 10^54
    dw 27
    dq 0x4589d971e4fe8402 ; 10^27
    dw 14
    dq 0x42d6bcc41e900000 ; 10^14
    dw 8
    dq 0x4197d78400000000 ; 10^8
    dw 4
    dq 0x40c3880000000000 ; 10^4
    dw 1
    dq 0x4024000000000000 ; 10^1
%endif
