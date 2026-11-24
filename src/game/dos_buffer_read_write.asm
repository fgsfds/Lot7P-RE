bits 32

; DOS 3Fh/40h buffer read/write entries, retaining segment selection and error mapping.
dos_buffer_read_write:
.branch_0:
    push strict dword 0x3f00
.branch_5:
    push ds
    mov ds, ecx
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    db 0x8b, 0xd3 ; mov edx, ebx (load-form encoding)
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    mov eax, dword [esp + 4]
    int 0x21
    pop ds
    push ds
    jb short .branch_1e
    mov ebx, dword [esp + 0xc]
    mov dword [ebx], eax
.branch_1e:
    call FUNCTION_3B3C8
    pop ds
    add esp, 4
    ret 4
    push strict dword 0x4000
    jmp short .branch_5
