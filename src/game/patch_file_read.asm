bits 32

; Read through the DOS wrapper and publish the patch-file error word.
patch_file_read:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    sub esp, 4
    mov esi, eax
    mov eax, edx
    lea edx, [ebp - 0xc]
    push edx
    xor edx, edx
    mov ecx, ds
    mov dx, bx
    mov ebx, eax
    mov eax, esi
    call FUNCTION_3AE04
    mov word [PATCH_FILE_ERROR], ax
    mov eax, dword [ebp - 0xc]
    lea esp, [ebp - 8]
    pop esi
    pop ecx
    pop ebp
    ret
