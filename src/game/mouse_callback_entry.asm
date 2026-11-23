bits 32

; Restore DS and dispatch a far mouse callback with its event register fields.
; Far entry/return. The near callback receives event, buttons, X, Y in EAX, EDX, EBX, ECX,
; plus two stack dwords for the packet offset and selector. Preserve register/stack order.
mouse_callback_entry:
    push ds
    call LOAD_DATA_SELECTOR
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x1c
    mov dword [ebp - 0x10], eax
    mov dword [ebp - 0x14], ebx
    mov dword [ebp - 4], ecx
    mov dword [ebp - 0xc], edx
    mov dword [ebp - 8], esi
    cmp dword [MOUSE_CALLBACK], 0
    je short .return_far
    test dword [ebp - 0x10], 0xff80
    je short .no_packet
    mov eax, dword [ebp - 8]
    and eax, 0xffff
    shl eax, 4
    mov word [ebp - 0x18], ds
    mov dword [ebp - 0x1c], eax
    jmp short .invoke_callback
.no_packet:
    mov word [ebp - 0x18], 0
    mov dword [ebp - 0x1c], 0
.invoke_callback:
    mov eax, dword [ebp - 0x18]
    mov edx, dword [ebp - 0x1c]
    and eax, 0xffff
    push eax
    push edx
    mov ecx, dword [ebp - 0xc]
    mov ebx, dword [ebp - 4]
    mov edx, dword [ebp - 0x14]
    mov eax, dword [ebp - 0x10]
    call dword [MOUSE_CALLBACK]
.return_far:
    mov esp, ebp
    pop ebp
    pop edi
    pop ds
    retf
