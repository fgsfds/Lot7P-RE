bits 32

; Bind string-input callbacks and invoke the common formatted scanner.
scan_string_variadic:
    push ebp
    mov ebp, esp
    sub esp, 0x14
    mov dword [ebp - 0x14], CODE_2F422
    mov dword [ebp - 0xc], eax
    lea eax, [ebp - 0x14]
    mov dword [ebp - 0x10], CODE_2F43F
    call SCAN_FORMATTED
    mov esp, ebp
    pop ebp
    ret
