bits 32

; Execute an interrupt through input/output register records and capture carry and segment results.
execute_dos_interrupt:
    push ebp
    push es
    push ebx
    push ds
    push edx
    call LOAD_INTERRUPT_REGISTERS
    push ds
    push edi
    db 0x8b, 0xec ; mov ebp, esp (original register encoding)
    mov edi, dword [ebp + 8]
    mov ds, word [ebp + 0xc]
    mov dword [edi], eax
    mov dword [edi + 4], ebx
    mov dword [edi + 8], ecx
    mov dword [edi + 0xc], edx
    mov dword [edi + 0x10], esi
    pop dword [edi + 0x14]
    db 0x1b, 0xc0 ; sbb eax, eax (original register encoding)
    mov dword [edi + 0x18], eax
    pop eax
    pop ebx
    pop ebx
    pop ebx
    mov word [ebx + 6], ax
    mov word [ebx], es
    pop es
    pop ebp
    ret
