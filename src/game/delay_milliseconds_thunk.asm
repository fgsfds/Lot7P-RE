bits 32

; Tail-delegate the calibrated millisecond delay.
delay_milliseconds_thunk:
    jmp near DELAY_MILLISECONDS
