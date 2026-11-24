bits 32

; Seek a patch file, returning the library error code on failure.
patch_file_seek:
    push ebp
    mov ebp, esp
    call SEEK_HANDLE
    test eax, eax
    jge short .branch_15
    mov eax, 0x10
    mov esp, ebp
    pop ebp
    ret
.branch_15:
    xor eax, eax
    mov esp, ebp
    pop ebp
    ret
    nop
