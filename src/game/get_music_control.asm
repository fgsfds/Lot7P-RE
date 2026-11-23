bits 32

; Delegate a music control query when a device is selected, otherwise return zero.
; Return zero if no device is selected; otherwise preserve the original tail transfer.
get_music_control:
    cmp dword [MUSIC_DEVICE], -1
    jne near FUNCTION_2BAEC
    xor eax, eax
    ret
