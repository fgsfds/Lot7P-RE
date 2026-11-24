bits 32

; Execute an interrupt through the extended register record, saving flags and segment results.
execute_extended_interrupt:
    pushad
    push gs
    push fs
    push es
    push ds
    push edx
    call LOAD_EXTENDED_INTERRUPT_REGISTERS
    push ebx
    push ds
    push ebp
    db 0x8b, 0xec ; mov ebp, esp (original register encoding)
    mov ebx, dword [ebp + 0xc]
    mov ds, word [ebp + 0x10]
    mov dword [ebx], eax
    pushfd
    pop eax
    mov word [ebx + 0x24], ax
    mov dword [ebx + 8], ecx
    mov dword [ebx + 0xc], edx
    mov dword [ebx + 0x14], esi
    mov dword [ebx + 0x18], edi
    pop dword [ebx + 0x10]
    pop eax
    mov word [ebx + 0x1c], ax
    pop dword [ebx + 4]
    mov word [ebx + 0x1e], es
    mov word [ebx + 0x20], fs
    mov word [ebx + 0x22], gs
    add esp, 8
    pop es
    pop fs
    pop gs
    popad
    ret
