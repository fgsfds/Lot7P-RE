bits 32

; Campaign bounded copy: EAX destination, EDX source, EBX limit; NUL-pad the tail.
copy_string_padded:
%if !PROLOGUE
    push ecx
    push esi
    mov esi, eax
    jmp short .more_bytes
.copy_byte:
    cmp byte [edx], 0
    je short .pad_zeroes
    dec ebx
    mov cl, byte [edx]
    inc edx
    mov byte [eax], cl
    inc eax
.more_bytes:
    test ebx, ebx
    jne short .copy_byte
.pad_zeroes:
    test ebx, ebx
    je short .done
    dec ebx
    mov byte [eax], 0
    inc eax
    jmp short .pad_zeroes
.done:
    mov eax, esi
    pop esi
    pop ecx
    ret
%endif
