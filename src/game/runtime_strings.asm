bits 32

ascii_uppercase:
    push ebx
    push edx
    mov ebx, eax
.next:
    mov dl, [eax]
    test dl, dl
    jz short .done
    sub dl, 'a'
    cmp dl, 'z' - 'a'
    ja short .advance
    add dl, 'A'
    mov [eax], dl
.advance:
    inc eax
    jmp short .next
.done:
    mov eax, ebx
    pop edx
    pop ebx
    ret

compare_prefix:
    push ecx
.next:
    test ebx, ebx
    jnz short .compare
.equal:
    xor eax, eax
    jmp short .done
.compare:
    mov cl, [eax]
    cmp cl, [edx]
    je short .matched
    movzx eax, byte [eax]
    movzx edx, byte [edx]
    sub eax, edx
    jmp short .done
.matched:
    cmp byte [eax], 0
    je short .equal
    dec ebx
    inc edx
    inc eax
    jmp short .next
.done:
    pop ecx
    ret

string_copy:
    push ecx
    push eax
.next:
    mov cl, [edx]
    mov [eax], cl
    cmp cl, 0
    je short .done
    mov cl, [edx + 1]
    add edx, byte 2
    mov [eax + 1], cl
    add eax, strict dword 2
    cmp cl, 0
    jne short .next
.done:
    pop eax
    pop ecx
    ret

find_char:
    push ebx
    mov ebx, edx
.next:
    xor edx, edx
    mov dl, [eax]
    cmp edx, ebx
    je short .done
    mov edx, eax
    inc eax
    cmp byte [edx], 0
    jne short .next
    xor eax, eax
.done:
    pop ebx
    ret

string_length:
    push ecx
    push edi
    mov edi, eax
    push es
    mov eax, ds
    mov es, eax
    sub ecx, ecx
    dec ecx
    xor eax, eax
    repne scasb
    not ecx
    dec ecx
    pop es
    mov eax, ecx
    pop edi
    pop ecx
    ret

string_append:
    push ecx
    push esi
    push edi
    mov edi, eax
    mov esi, edx
    push es
    mov eax, ds
    mov es, eax
    push edi
    sub ecx, ecx
    dec ecx
    xor eax, eax
    repne scasb
    dec edi
.copy:
    lodsw
    test al, al
    jz short .terminate
    stosw
    test ah, ah
    jz short .done
    lodsw
    test al, al
    jz short .terminate
    stosw
    test ah, ah
    jnz short .copy
    ; The TEST consumes the STOSB opcode when AH is already zero.
    db 0xa8
.terminate:
    stosb
.done:
    pop edi
    pop es
    mov eax, edi
    pop edi
    pop esi
    pop ecx
    ret
