bits 32

; Search EAX string for EDX substring; retain overlapping instruction entries.
find_substring:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 8
    mov esi, eax
    mov ebx, edx
    cmp byte [edx], 0
    je near .done
    cmp byte [edx + 1], 0
    jne short .measure_strings
    mov dl, byte [edx]
.single_byte_loop:
    lodsw
    cmp al, dl
    je short .first_byte_match
    test al, al
    je short .single_byte_missing
    cmp ah, dl
    je short .second_byte_match
    test ah, ah
    jne short .single_byte_loop
.single_byte_missing:
    xor esi, esi
    db 0x66, 0xa9 ; TEST AX consumes the following instruction bytes on the linear path.
.first_byte_match:
    dec esi
.second_byte_match:
    dec esi
    mov eax, esi
    jmp near .done
.measure_strings:
    mov ecx, 0xffffffff
    mov edi, eax
    xor al, al
    push es
    jecxz short .haystack_missing
    mov edx, ds
    mov es, edx
    repne scasb
    jne short .haystack_missing
    dec edi
    db 0x66, 0xa9 ; TEST AX consumes the following instruction bytes on the linear path.
.haystack_missing:
    mov edi, ecx
    pop es
    mov dword [ebp - 4], edi
    mov edi, ebx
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
    mov dword [ebp - 8], ecx
.search_candidate:
    mov ecx, dword [ebp - 4]
    sub ecx, esi
    cmp ecx, dword [ebp - 8]
    jl short .missing
    mov edi, esi
    mov al, byte [ebx]
    push es
    jecxz short .candidate_missing
    mov edx, ds
    mov es, edx
    repne scasb
    jne short .candidate_missing
    dec edi
    db 0x66, 0xa9 ; TEST AX consumes the following instruction bytes on the linear path.
.candidate_missing:
    mov edi, ecx
    pop es
    mov edx, edi
    test edi, edi
    je short .missing
    mov ecx, dword [ebp - 8]
    mov esi, edi
    mov edi, ebx
    push es
    mov eax, ds
    mov es, eax
    xor eax, eax
    repe cmpsb
    je short .compare_done
    sbb eax, eax
    sbb eax, -1
.compare_done:
    pop es
    test eax, eax
    jne short .next_candidate
    mov eax, edx
    jmp short .done
.next_candidate:
    lea esi, [edx + 1]
    jmp short .search_candidate
.missing:
    xor eax, eax
.done:
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
