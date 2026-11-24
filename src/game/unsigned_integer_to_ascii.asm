bits 32

; Unsigned integer to ascii.
; EAX: unsigned value, EDX: destination, EBX: base. Preserve division, reverse-digit buffer, and final NUL.
unsigned_integer_to_ascii:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x28
    mov ecx, eax
    mov dword [ebp - 4], edx
    mov edi, ebx
    mov byte [ebp - 0x28], 0
    mov ebx, 1
    mov esi, edx
.extract_digit:
    mov eax, ecx
    xor edx, edx
    div edi
    mov dl, byte cs:[edx + DIGITS_TABLE]
    mov eax, ecx
    mov byte [ebp + ebx - 0x28], dl
    xor edx, edx
    div edi
    inc ebx
    mov ecx, eax
    test eax, eax
    jne short .extract_digit
.write_digit:
    dec ebx
    mov dl, byte [ebp + ebx - 0x28]
    mov byte [esi], dl
    inc esi
    test dl, dl
    jne short .write_digit
    mov eax, dword [ebp - 4]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
