bits 32

; Reset music services and clear the saved music error.
; Preserve the service call and subsequent zero write to the shared error field.
reset_music_error:
    push edx
    call FUNCTION_2BB60
    xor edx, edx
    xor eax, eax
    mov dword [MUSIC_ERROR], edx
    pop edx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
