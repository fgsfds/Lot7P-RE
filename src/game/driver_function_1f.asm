bits 32

; Invoke real-mode driver function 1Fh without retrieving a packet.
; Return EAX: the low word of the real-mode driver result.
driver_function_1f:
    push strict dword 0x1c
    call CHECK_STACK
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 0
    xor edx, edx
    mov eax, 0x1f
    call CALL_REAL_MODE_DRIVER
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
