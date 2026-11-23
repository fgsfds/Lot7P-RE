bits 32

; Remove the mouse callback and release the extension packet when initialized.
; MOUSE_SELECTOR_WINDOW preserves the same packed-selector load used at initialization.
shutdown_mouse_extension:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0
    cmp dword [MOUSE_READY], 0
    je short .return
    xor edx, edx
    xor eax, eax
    call SET_MOUSE_CALLBACK
    cmp dword [MOUSE_PACKET_OFFSET], 0
    jne short .free_packet
    cmp word [MOUSE_PACKET_SELECTOR], 0
    je short .clear_state
.free_packet:
    mov eax, dword [MOUSE_SELECTOR_WINDOW]
    sar eax, 0x10
    call FREE_MOUSE_PACKET
    mov word [MOUSE_PACKET_SELECTOR], 0
    mov dword [MOUSE_PACKET_OFFSET], 0
.clear_state:
    mov dword [MOUSE_READY], 0
.return:
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
