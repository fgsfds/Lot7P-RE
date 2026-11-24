bits 32

; Close a patch file and map its error result.
patch_file_close:
    push ebp
    mov ebp, esp
    call FUNCTION_3AE38
    mov word [PATCH_FILE_ERROR], ax
    test ax, ax
    je short .branch_18
    mov eax, 0x10
.branch_18:
    mov esp, ebp
    pop ebp
    ret
