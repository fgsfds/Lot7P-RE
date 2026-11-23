bits 32

; Initialize interrupt 33h and probe the mouse extension through a conventional-memory packet.
; Return EAX: readiness. The packet pointer uses DS; its allocation selector is separate.
; MOUSE_SELECTOR_WINDOW starts two bytes before the allocation selector: preserve the
; original dword load and arithmetic shift that extract that selector.
initialize_mouse_extension:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x14
    mov dword [ebp - 4], 0
    cmp dword [MOUSE_READY], 0
    je short .check_vector
    mov dword [ebp - 8], 1
    jmp near .return
.check_vector:
    mov dword [MOUSE_EXTENSION_BYTE], 0
    mov eax, 0x33
    call GET_INTERRUPT_VECTOR
    mov ebx, edx
    mov ecx, eax
    test ecx, ecx
    jne short .reset_mouse
    test bx, bx
    jne short .reset_mouse
    mov dword [ebp - 8], 0
    jmp near .return
.reset_mouse:
    mov dword [INTERRUPT_EAX], 0
    mov ebx, INTERRUPT_EAX
    mov edx, INTERRUPT_EAX
    mov eax, 0x33
    call INT386
    cmp dword [INTERRUPT_EAX], 0
    jne short .allocate_packet
    mov dword [ebp - 8], 0
    jmp near .return
.allocate_packet:
    mov ebx, MOUSE_ALLOCATION_SELECTOR
    mov edx, MOUSE_ALLOCATION_SEGMENT
    mov eax, 0x40
    call ALLOCATE_MOUSE_PACKET
    mov ebx, edx
    mov ecx, eax
    mov word [MOUSE_PACKET_SELECTOR], bx
    mov dword [MOUSE_PACKET_OFFSET], ecx
    cmp dword [MOUSE_PACKET_OFFSET], 0
    jne short .query_extension
    cmp word [MOUSE_PACKET_SELECTOR], 0
    jne short .query_extension
    mov dword [ebp - 8], 0
    jmp near .return
.query_extension:
    mov ebx, ss
    lea edx, [ebp - 0x14]
    mov eax, ebx
    mov ebx, edx
    mov edx, eax
    mov eax, ebx
    call QUERY_MOUSE_EXTENSION
    test eax, eax
    je short .check_query
    mov dword [ebp - 4], 1
.check_query:
    cmp dword [ebp - 4], 0
    je short .cleanup_if_failed
    cmp byte [ebp - 0x14], 0
    je short .cleanup_if_failed
    xor eax, eax
    mov al, byte [ebp - 0x14]
    mov dword [MOUSE_EXTENSION_BYTE], eax
    mov dword [MOUSE_READY], 1
.cleanup_if_failed:
    cmp dword [MOUSE_READY], 0
    jne short .result
    cmp dword [MOUSE_PACKET_OFFSET], 0
    jne short .free_packet
    cmp word [MOUSE_PACKET_SELECTOR], 0
    je short .result
.free_packet:
    mov eax, dword [MOUSE_SELECTOR_WINDOW]
    sar eax, 0x10
    call FREE_MOUSE_PACKET
    mov word [MOUSE_PACKET_SELECTOR], 0
    mov dword [MOUSE_PACKET_OFFSET], 0
.result:
    mov eax, dword [MOUSE_READY]
    mov dword [ebp - 8], eax
.return:
    mov eax, dword [ebp - 8]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
