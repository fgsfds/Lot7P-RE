bits 32

; Simulate real-mode interrupt 33h through DPMI 0300h using supplied registers.
; EAX: real-mode register structure. INT386X sets ES from DS for DPMI ES:EDI.
simulate_mouse_interrupt:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 4
    mov dword [ebp - 4], eax
    mov ebx, 0xc
    xor edx, edx
    mov eax, SEGMENT_REGISTERS
    call FILL_BYTES
    mov dword [INTERRUPT_EAX], 0x300
    mov dword [INTERRUPT_EBX], 0x33
    mov dword [INTERRUPT_ECX], 0
    mov eax, dword [ebp - 4]
    mov dword [INTERRUPT_EDI], eax
    mov eax, ds
    mov ebx, dword [ebp - 4]
    mov edx, eax
    mov eax, ebx
    mov word [SEGMENT_REGISTERS], dx
    mov ecx, SEGMENT_REGISTERS
    mov ebx, INTERRUPT_EAX
    mov edx, INTERRUPT_EAX
    mov eax, 0x31
    call INT386X
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
