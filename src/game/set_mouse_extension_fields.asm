bits 32

; Encode three scaled fields and invoke mouse extension function 5330h.
; EAX, EDX, EBX: three signed input fields. Preserve signed divisions and x86 shift masking.
set_mouse_extension_fields:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0xc
    mov dword [ebp - 0xc], eax
    mov dword [ebp - 8], edx
    mov dword [ebp - 4], ebx
    mov ebx, 0x32
    xor edx, edx
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call FILL_BYTES
    mov dword [MOUSE_REAL_MODE_EAX], 0x5330
    mov ebx, 5
    mov eax, dword [ebp - 4]
    mov edx, dword [ebp - 4]
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    mov ecx, 5
    mov eax, dword [ebp - 8]
    mov edx, dword [ebp - 8]
    sar edx, 0x1f
    idiv ecx
    add ebx, 8
    mov cl, bl
    shl eax, cl
    mov dword [MOUSE_REAL_MODE_EBX], eax
    mov ebx, 0x28
    mov eax, dword [ebp - 0xc]
    mov edx, dword [ebp - 0xc]
    sar edx, 0x1f
    idiv ebx
    mov dword [MOUSE_REAL_MODE_ECX], eax
    mov eax, MOUSE_REAL_MODE_REGISTERS
    call SIMULATE_MOUSE_INTERRUPT
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
