bits 32

; Register a protected-mode mouse callback and event mask through interrupt 33h.
; EAX: near callback address, EDX: event mask. A null callback disables dispatch.
set_mouse_callback:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x10
    mov dword [ebp - 8], eax
    mov dword [ebp - 4], edx
    mov word [ebp - 0xc], cs
    mov dword [ebp - 0x10], MOUSE_CALLBACK_ENTRY
    mov eax, dword [ebp - 8]
    mov dword [MOUSE_CALLBACK], eax
    mov eax, SEGMENT_REGISTERS
    call READ_SEGMENT_REGISTERS
    mov dword [INTERRUPT_EAX], 0xc
    mov eax, dword [ebp - 4]
    mov dword [INTERRUPT_ECX], eax
    mov eax, dword [ebp - 0x10]
    mov dword [INTERRUPT_EDX], eax
    mov eax, dword [ebp - 0xc]
    mov ebx, dword [ebp - 0x10]
    mov edx, eax
    mov eax, ebx
    mov word [SEGMENT_REGISTERS], dx
    mov ecx, SEGMENT_REGISTERS
    mov ebx, INTERRUPT_EAX
    mov edx, INTERRUPT_EAX
    mov eax, 0x33
    call INT386X
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
