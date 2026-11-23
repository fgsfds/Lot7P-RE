bits 32

; Select a music error string from an eight-entry relocated table.
; Index adjustment and saved-error lookup are retained without normalizing error codes.
music_error_message_block:
    dd CODE_BASE + .branch_30
    dd CODE_BASE + .branch_30
    dd CODE_BASE + .branch_45
    dd CODE_BASE + .branch_4b
    dd CODE_BASE + .branch_51
    dd CODE_BASE + .branch_57
    dd CODE_BASE + .branch_5d
    dd CODE_BASE + .branch_63
.branch_20:
    add eax, 2
    cmp eax, 7
    ja short .branch_69
    jmp dword cs:[eax*4 + MUSIC_ERROR_MESSAGE_TABLE]
.branch_30:
    mov eax, dword [MUSIC_ERROR]
    add eax, 2
    cmp eax, 7
    ja short .branch_69
    jmp dword cs:[eax*4 + MUSIC_ERROR_MESSAGE_TABLE]
.branch_45:
    mov eax, MUSIC_OK_MESSAGE
    ret
.branch_4b:
    mov eax, MUSIC_DRIVER_ERROR_MESSAGE
    ret
.branch_51:
    mov eax, INVALID_MUSIC_DEVICE_MESSAGE
    ret
.branch_57:
    mov eax, INVALID_MUSIC_FILE_MESSAGE
    ret
.branch_5d:
    mov eax, MUSIC_ERROR_MESSAGE_4
    ret
.branch_63:
    mov eax, MUSIC_ERROR_MESSAGE_5
    ret
.branch_69:
    mov eax, UNKNOWN_MUSIC_ERROR_MESSAGE
    ret
    nop

music_error_message equ music_error_message_block + 32
