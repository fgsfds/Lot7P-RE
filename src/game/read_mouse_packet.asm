bits 32

; Invoke mouse extension function 5301h and copy its fourteen-byte response.
; DX:EAX: destination selector:offset. Copy three dwords and one word using the direction flag at the copy.
read_mouse_packet:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 8
    mov word [ebp - 4], dx
    mov dword [ebp - 8], eax
    mov ebx, 0x32
    xor edx, edx
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call FILL_BYTES
    mov dword [MOUSE_REAL_MODE_EAX], 0x5301
    mov ax, word [MOUSE_ALLOCATION_SEGMENT]
    mov word [MOUSE_REAL_MODE_DS], ax
    mov dword [MOUSE_REAL_MODE_EDX], 0
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call SIMULATE_MOUSE_INTERRUPT
    mov esi, dword [MOUSE_PACKET_OFFSET]
    push es
    les edi, [ebp - 8]
    movsd
    movsd
    movsd
    movsw
    pop es
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
