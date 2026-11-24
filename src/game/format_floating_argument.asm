bits 32

; Format a floating argument through the runtime format descriptor.
format_floating_argument:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0xc
    mov esi, eax
    mov edi, ebx
    xor ecx, ecx
    mov dword [edi + 0xc], ecx
    mov dword [ebp - 4], ecx
    mov ch, byte [edi + 0x15]
    mov ebx, ds
    mov cl, ch
    cmp ch, 0x47
    jb short .branch_3e
    jbe short .branch_4b
    cmp ch, 0x66
    jb short .branch_34
    jbe short .branch_62
    cmp ch, 0x67
    je short .branch_4b
    jmp near .branch_cd
.branch_34:
    cmp ch, 0x65
    je short .branch_5b
    jmp near .branch_cd
.branch_3e:
    cmp ch, 0x45
    jb near .branch_cd
    jbe short .branch_5b
    jmp short .branch_62
.branch_4b:
    cmp dword [edi + 8], 0
    jne short .branch_58
    mov dword [edi + 8], 1
.branch_58:
    sub ch, 2
.branch_5b:
    mov dword [ebp - 4], 1
.branch_62:
    add dword [edx], 8
    mov edx, dword [edx]
    mov eax, dword [edx - 8]
    mov dword [ebp - 0xc], eax
    mov eax, dword [edx - 4]
    mov dword [ebp - 8], eax
    cmp dword [edi + 8], -1
    jne short .branch_80
    mov dword [edi + 8], 6
.branch_80:
    mov al, byte [edi + 0x15]
    and al, 0x5f
    movzx eax, al
    push eax
    xor eax, eax
    mov al, ch
    push eax
    lea edx, [ebp - 0xc]
    push 3
    mov ebx, dword [edi + 8]
    push dword [ebp - 4]
    xor ecx, ecx
    push 0x27
    mov eax, esi
    call FUNCTION_3AFCA
    cmp byte [esi], 0x2a
    jne short .branch_ad
    mov byte [edi + 0x16], 0x2a
.branch_ad:
    mov byte [esi + 0x27], 0
.branch_b1:
    cmp byte [esi], 0x20
    jne short .branch_b9
    inc esi
    jmp short .branch_b1
.branch_b9:
    mov eax, esi
    mov edx, edi
    mov ebx, ds
    call FUNCTION_3795B
    mov eax, esi
    mov dword [edi + 8], 0xffffffff
.branch_cd:
    mov dx, bx
    mov esp, ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
