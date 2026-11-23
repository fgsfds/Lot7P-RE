bits 32

; Invoke mouse extension function 53C2h and return its EAX result.
; Return the real-mode EAX field after invoking 53C2h.
mouse_extension_function_c2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 4
    mov ebx, 0x32
    xor edx, edx
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call FILL_BYTES
    mov dword [MOUSE_REAL_MODE_EAX], 0x53c2
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call SIMULATE_MOUSE_INTERRUPT
    mov eax, dword [MOUSE_REAL_MODE_EAX]
    mov dword [ebp - 4], eax
    mov eax, dword [ebp - 4]
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
