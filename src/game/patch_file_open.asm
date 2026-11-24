bits 32

; Open a patch file and return its handle or the negated error code.
patch_file_open:
    push ebp
    mov ebp, esp
    push ebx
    push edx
    sub esp, 4
    lea ebx, [ebp - 0xc]
    xor edx, edx
    call FUNCTION_3AE47
    mov word [PATCH_FILE_ERROR], ax
    test ax, ax
    jne short .branch_22
    mov eax, dword [ebp - 0xc]
    jmp short .branch_25
.branch_22:
    cwde
    neg eax
.branch_25:
    lea esp, [ebp - 8]
    pop edx
    pop ebx
    pop ebp
    ret
