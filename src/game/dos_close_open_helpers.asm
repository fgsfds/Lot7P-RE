bits 32

; DOS close/open wrappers and the runtime errno publication entry.
dos_close_open_helpers:
.branch_0:
    push ebx
    db 0x66, 0x8b, 0xd8 ; mov bx, ax (load-form encoding)
    mov ah, 0x3e
    int 0x21
    call FUNCTION_3B3C8
    pop ebx
    ret
    xchg edx, eax
    mov ah, 0x3d
    int 0x21
    jb short .branch_18
    mov dword [ebx], eax
.branch_18:
    call FUNCTION_3B3C8
    ret
    mov dword [STATE_37D4], eax
    ret
