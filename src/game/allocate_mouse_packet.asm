bits 32

; Round bytes to paragraphs, allocate DOS memory, and return its linear pointer and selectors.
; EAX: byte count, EDX: segment-output pointer, EBX: allocation-selector-output pointer.
; Return DX:EAX: DS:linear address on success, zero:zero on failure; upper EDX unspecified.
; The original reads a dword at segment-output minus two and shifts arithmetically;
; this assumes accessible preceding bytes and must not be simplified in stage one.
allocate_mouse_packet:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x20
    mov dword [ebp - 0xc], eax
    mov dword [ebp - 8], edx
    mov dword [ebp - 0x10], ebx
    mov eax, dword [ebp - 0xc]
    add eax, 0xf
    shr eax, 4
    mov dword [ebp - 4], eax
    mov word [ebp - 0x14], 0
    mov dword [ebp - 0x18], 0
    mov eax, dword [ebp - 8]
    mov word [eax], 0
    mov eax, dword [ebp - 0x10]
    mov word [eax], 0
    mov eax, SEGMENT_REGISTERS
    call READ_SEGMENT_REGISTERS
    mov dword [INTERRUPT_EAX], 0x100
    mov eax, dword [ebp - 4]
    mov dword [INTERRUPT_EBX], eax
    mov ebx, INTERRUPT_EAX
    mov edx, INTERRUPT_EAX
    mov eax, 0x31
    call INT386
    cmp dword [INTERRUPT_CARRY], 0
    jne short .return_pointer
    mov dx, word [INTERRUPT_EAX]
    mov eax, dword [ebp - 8]
    mov word [eax], dx
    mov dx, word [INTERRUPT_EDX]
    mov eax, dword [ebp - 0x10]
    mov word [eax], dx
    mov eax, dword [ebp - 8]
    mov eax, dword [eax - 2]
    sar eax, 0x10
    shl eax, 4
    mov word [ebp - 0x14], ds
    mov dword [ebp - 0x18], eax
.return_pointer:
    mov eax, dword [ebp - 0x14]
    mov word [ebp - 0x1c], ax
    mov eax, dword [ebp - 0x18]
    mov dword [ebp - 0x20], eax
    mov edx, dword [ebp - 0x1c]
    mov eax, dword [ebp - 0x20]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
