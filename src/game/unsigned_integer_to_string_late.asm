bits 32

; Convert unsigned EAX to EDX text in EBX base using the relocated digit alphabet.
unsigned_integer_to_string_late:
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
.branch_1b:
    mov eax, ecx
    xor edx, edx
    div edi
    mov dl, byte cs:[edx + INTEGER_DIGITS]
    mov eax, ecx
    mov byte [ebp + ebx - 0x28], dl
    xor edx, edx
    div edi
    inc ebx
    mov ecx, eax
    test eax, eax
    jne short .branch_1b
.branch_39:
    dec ebx
    mov dl, byte [ebp + ebx - 0x28]
    mov byte [esi], dl
    inc esi
    test dl, dl
    jne short .branch_39
    mov eax, dword [ebp - 4]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
