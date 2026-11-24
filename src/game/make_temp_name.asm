bits 32

; EAX destination, EDX suffix: t + four seed digits + _ + two suffix digits + .tmp.
make_temp_name:
    push ebx
    push ecx
    push esi
    push edi
    mov ecx, eax
    mov edi, edx
    call TEMP_NAME_SEED
    mov edx, 4
    mov ebx, eax
    mov esi, ecx
    mov byte [ecx], 0x74
    add edx, ecx
    jmp short .more_seed_digits
.seed_digit:
    mov eax, ebx
    and eax, 0xf
    shr ebx, 4
    call HEX_DIGIT
    mov byte [edx], al
    dec edx
.more_seed_digits:
    cmp edx, esi
    jne short .seed_digit
    mov eax, edi
    sar eax, 4
    and eax, 0xf
    mov byte [ecx + 5], 0x5f
    call HEX_DIGIT
    mov byte [ecx + 6], al
    mov eax, edi
    and eax, 0xf
    call HEX_DIGIT
    mov byte [ecx + 7], al
    mov byte [ecx + 8], 0x2e
    mov byte [ecx + 9], 0x74
    mov byte [ecx + 0xa], 0x6d
    mov byte [ecx + 0xb], 0x70
    mov byte [ecx + 0xc], 0
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
