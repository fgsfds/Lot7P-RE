bits 32

; Pass a stack argument list and format string to the stream formatter.
; Stack: format followed by variadic arguments. Preserve the original argument-list pointer indirection.
print_formatted:
    push ebx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 4
    lea ebx, [ebp + 0x14]
    mov eax, PRINTF_STREAM
    mov dword [ebp - 4], ebx
    mov edx, dword [ebp + 0x10]
    lea ebx, [ebp - 4]
    call FORMAT_STREAM
    mov esp, ebp
    pop ebp
    pop edx
    pop ebx
    ret
