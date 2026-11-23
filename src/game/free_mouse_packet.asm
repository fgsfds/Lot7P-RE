bits 32

; Release the supplied conventional-memory selector through DPMI 0101h.
; EAX: allocation selector; preserve the original signed word extension to EDX.
free_mouse_packet:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 4
    mov dword [ebp - 4], eax
    mov dword [INTERRUPT_EAX], 0x101
    movsx eax, word [ebp - 4]
    mov dword [INTERRUPT_EDX], eax
    mov ebx, INTERRUPT_EAX
    mov edx, INTERRUPT_EAX
    mov eax, 0x31
    call INT386
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
