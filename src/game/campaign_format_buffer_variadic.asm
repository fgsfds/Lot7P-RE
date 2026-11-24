bits 32

; Campaign-only stack variadic formatter. Preserve callback binding and final NUL write.
%if CAMPAIGN
campaign_format_buffer_variadic:
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov esi, [ebp + 0x18]
    lea eax, [ebp + 0x20]
    mov edx, [ebp + 0x1c]
    mov [ebp - 4], eax
    mov ecx, BUFFER_EMIT_BYTE
    lea ebx, [ebp - 4]
    mov eax, esi
    call FORMAT_OUTPUT
    lea ebx, [esi + eax]
    mov byte [ebx], 0
    mov esp, ebp
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
%endif
