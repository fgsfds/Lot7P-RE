bits 32

; Select a device-name pointer for EAX indices zero through fifteen.
music_device_name:
    test eax, eax
    jl short .branch_9
    cmp eax, 0xf
    jle short .branch_f
.branch_9:
    mov eax, UNKNOWN_MUSIC_DEVICE_NAME
    ret
.branch_f:
    mov eax, dword [eax*4 + MUSIC_DEVICE_NAMES]
    ret
