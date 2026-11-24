bits 32

; Pass stack variadic arguments to the string scanner.
scan_string:
    push ebx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 4
    mov eax, dword [ebp + 0x10]
    lea ebx, [ebp + 0x18]
    mov dword [ebp - 4], ebx
    mov edx, dword [ebp + 0x14]
    lea ebx, [ebp - 4]
    call SCAN_STRING_VARIADIC
    mov esp, ebp
    pop ebp
    pop edx
    pop ebx
    ret
