bits 32

; Return the mouse-extension byte saved during initialization.
; Return EAX: the saved extension byte.
get_mouse_extension_byte:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, strict dword 4
    mov eax, dword [MOUSE_EXTENSION_BYTE]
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
