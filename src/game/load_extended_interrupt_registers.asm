bits 32

; Load extended registers and select the interrupt number modulo 256.
load_extended_interrupt_registers:
    and eax, strict dword 0xff
    lea eax, [nosplit eax + eax*2]
    lea eax, [eax + INTERRUPT_STUBS]
    push eax
    db 0x8b, 0xda ; mov ebx, edx (original register encoding)
    push dword [ebx + 0x1c]
    mov eax, dword [ebx]
    mov ecx, dword [ebx + 8]
    mov edx, dword [ebx + 0xc]
    mov esi, dword [ebx + 0x14]
    mov edi, dword [ebx + 0x18]
    mov ebp, dword [ebx + 0x10]
    mov es, word [ebx + 0x1e]
    mov fs, word [ebx + 0x20]
    mov gs, word [ebx + 0x22]
    mov ebx, dword [ebx + 4]
    pop ds
    ret
