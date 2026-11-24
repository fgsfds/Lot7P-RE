bits 32

; Get dos date.
; EAX: result record. Store day/month/year/weekday from DOS 21h/2Ah and return zero.
get_dos_date:
    push edx
    push ecx
    push ebx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov ah, 0x2a
    int 0x21
    mov word [ebx + 2], cx
    mov byte [ebx + 1], dh
    mov byte [ebx], dl
    mov byte [ebx + 4], al
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    pop ebx
    pop ecx
    pop edx
    ret
