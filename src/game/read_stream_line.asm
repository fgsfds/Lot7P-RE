bits 32

; Read a bounded line, preserving stream status and distinguishing partial input from EOF/error.
read_stream_line:
    push ecx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 4
    push eax
    mov esi, edx
    mov edx, dword [ebx + 0xc]
    and edx, 0x30
    and byte [ebx + 0xc], 0xcf
    mov dword [ebp - 4], edx
    mov edx, eax
.branch_1a:
    dec esi
    test esi, esi
    jle short .branch_35
    mov eax, ebx
    call READ_STREAM_BYTE
    mov ecx, eax
    cmp eax, -1
    je short .branch_35
    mov byte [edx], cl
    inc edx
    cmp cl, 0xa
    jne short .branch_1a
.branch_35:
    cmp ecx, -1
    jne short .branch_4e
    cmp edx, dword [ebp - 8]
    je short .branch_45
    test byte [ebx + 0xc], 0x20
    je short .branch_4e
.branch_45:
    mov dword [ebp - 8], 0
    jmp short .branch_51
.branch_4e:
    mov byte [edx], 0
.branch_51:
    mov edx, dword [ebp - 4]
    mov eax, dword [ebp - 8]
    or dword [ebx + 0xc], edx
    mov esp, ebp
    pop ebp
    pop esi
    pop ecx
    ret
