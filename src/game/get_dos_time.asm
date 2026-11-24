bits 32

; Get dos time.
; EAX: result record. Store hour/minute/second/hundredths from DOS 21h/2Ch and return zero.
get_dos_time:
    push edx
    push ecx
    push ebx
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov ah, 0x2c
    int 0x21
    mov byte [ebx], ch
    mov byte [ebx + 1], cl
    mov byte [ebx + 2], dh
    mov byte [ebx + 3], dl
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    pop ebx
    pop ecx
    pop edx
    ret
