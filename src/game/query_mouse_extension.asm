bits 32

; Invoke mouse extension function 53C1h and copy its ten-byte response.
; DX:EAX: destination selector:offset. Return EAX: whether returned real-mode EAX equals one.
; ES is saved/restored; the original MOVS instructions retain their DF dependence.
query_mouse_extension:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0x10
    mov word [ebp - 8], dx
    mov dword [ebp - 0xc], eax
    mov ebx, 0x32
    xor edx, edx
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call FILL_BYTES
    mov dword [MOUSE_REAL_MODE_EAX], 0x53c1
    mov ax, word [MOUSE_ALLOCATION_SEGMENT]
    mov word [MOUSE_REAL_MODE_DS], ax
    mov dword [MOUSE_REAL_MODE_EDX], 0
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call SIMULATE_MOUSE_INTERRUPT
    mov esi, dword [MOUSE_PACKET_OFFSET]
    push es
    les edi, [ebp - 0xc]
    movsd
    movsd
    movsw
    pop es
    cmp dword [MOUSE_REAL_MODE_EAX], 1
    jne short .query_failed
    mov dword [ebp - 0x10], 1
    jmp short .result
.query_failed:
    mov dword [ebp - 0x10], 0
.result:
    mov eax, dword [ebp - 0x10]
    mov dword [ebp - 4], eax
    mov eax, dword [ebp - 4]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
