bits 32

; Fill a near buffer using DS for the destination segment.
fill_bytes:
    push ecx
    push edi
    mov ecx, ebx
    mov edi, eax
    mov al, dl
    push es
    push ds
    pop es
    push edi
    mov ah, al
    shr ecx, 1
    db 0xf2, 0x66, 0xab  ; repne stosw, with the original prefix order
    adc ecx, ecx
    repne stosb
    pop edi
    pop es
    mov eax, edi
    pop edi
    pop ecx
    ret
