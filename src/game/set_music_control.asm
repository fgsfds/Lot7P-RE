bits 32

; Clamp a byte-valued music control argument and delegate when a device is selected.
; EAX is clamped to 0..255 before the conditional tail transfer.
; The precise backend meaning of this byte-valued control remains unresolved.
set_music_control:
    test eax, eax
    jge short .branch_6
    xor eax, eax
.branch_6:
    cmp eax, 0xff
    jl short .branch_12
    mov eax, 0xff
.branch_12:
    cmp dword [MUSIC_DEVICE], -1
    jne near FUNCTION_2BA90
    ret
