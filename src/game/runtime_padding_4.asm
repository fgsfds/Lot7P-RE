bits 32

; Runtime padding 4.
; Two explicit zero bytes align the following timer-list helper.
runtime_padding_4:
    times 2 db 0
