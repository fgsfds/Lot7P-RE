bits 32

; Execute a software interrupt with explicit register and segment-register records.
dos_interrupt_segments:
    push esi
    push edi
    push ebp
    mov ebp, esp
    push ebx
    mov ebx, ecx
    mov esi, eax
    mov edi, edx
    mov edx, dword [ebp - 4]
    call EXECUTE_DOS_INTERRUPT
    mov eax, dword [ebp - 4]
    mov eax, dword [eax]
    leave
    pop edi
    pop esi
    ret
