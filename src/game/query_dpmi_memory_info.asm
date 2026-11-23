bits 32

; Invoke DPMI 0500h with the code-object buffer and return its first dword.
; The buffer address is an object-1 relocation; ES is loaded from DS as in the original.
query_dpmi_memory_info:
    push edi
    push es
    mov eax, ds
    mov es, eax
    mov ax, 0x500
    mov edi, DPMI_MEMORY_INFO
    int 0x31
    mov eax, dword [DPMI_MEMORY_INFO]
    pop es
    pop edi
    ret
