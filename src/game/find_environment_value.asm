bits 32

; Find a NAME= entry in the environment vector and return its value.
find_environment_value:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    push eax
    mov edi, dword [ENVIRONMENT_VECTOR]
    test edi, edi
    je short .missing
    test eax, eax
    je short .missing
    call STRING_LENGTH
    mov esi, eax
    jmp short .more_entries
.compare_entry:
    mov edx, dword [ebp - 4]
    mov eax, ecx
    mov ebx, esi
    call COMPARE_STRING_PREFIX
    test eax, eax
    jne short .next_entry
    lea eax, [ecx + esi]
    cmp byte [eax], 0x3d
    jne short .next_entry
    lea eax, [esi + 1]
    add eax, ecx
    jmp short .done
.next_entry:
    add edi, 4
.more_entries:
    mov ecx, dword [edi]
    test ecx, ecx
    jne short .compare_entry
.missing:
    xor eax, eax
.done:
    leave
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
