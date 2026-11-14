bits 32

; Copy dwords followed by the final zero to three bytes.
copy_bytes:
    push ecx
    push esi
    push edi
    mov edi, eax
    mov esi, edx
    mov ecx, ebx
    push es
    mov eax, ds
    mov es, eax
    push edi
    mov eax, ecx
    shr ecx, 2
    repne movsd
    db 0x8a, 0xc8  ; mov cl, al
    and cl, 3
    repne movsb
    pop edi
    pop es
    mov eax, edi
    pop edi
    pop esi
    pop ecx
    ret
