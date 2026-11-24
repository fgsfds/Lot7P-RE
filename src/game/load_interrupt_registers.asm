bits 32

; Load registers and return through the selected three-byte interrupt stub.
load_interrupt_registers:
    lea esi, [nosplit esi + esi*2]
    lea eax, [esi + INTERRUPT_STUBS]
    push eax
    mov es, word [ebx]
    mov bp, word [ebx + 6]
    mov eax, dword [edi]
    mov ebx, dword [edi + 4]
    mov ecx, dword [edi + 8]
    mov edx, dword [edi + 0xc]
    mov esi, dword [edi + 0x10]
    mov edi, dword [edi + 0x14]
    mov ds, ebp
    ret
