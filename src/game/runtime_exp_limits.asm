bits 32

; IEEE binary64 upper and lower comparison limits used by the exponential helper.
runtime_exp_limits:
    dq 0x40862e42fefa39ee ; upper exponential comparison limit
    dq 0xc0862e42fefa39ee ; lower exponential comparison limit
