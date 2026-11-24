bits 32

; Open stream.
; Open with the original zero sharing-mode argument.
open_stream:
    push ebx
    xor ebx, ebx
    call OPEN_SHARED_STREAM
    pop ebx
    ret
