bits 32

; Voice support operation at original retail campaign entry 0x35dcc; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_35dcc:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 0x14
    mov dword [ebp - 0x14], eax
    mov esi, edx
    mov dword [ebp - 0x10], ebx
    mov byte [ebp - 0xc], cl
    pushfw
    cli
    call FUNCTION_35BFB
    cmp dword [STATE_336C], 0
    je short .branch_35
    call FUNCTION_35C22
    popfw
    mov eax, 7
    jmp near .branch_10d
.branch_35:
    mov dword [STATE_336C], 1
    mov eax, dword [ebp - 0x14]
    mov eax, dword [eax + 4]
    mov edi, dword [ebp - 0x14]
    mov dword [ebp - 0x1c], eax
    mov ah, byte [ebp + 8]
    mov edi, dword [edi]
    test ah, 1
    je near .branch_eb
    cmp byte [STATE_F5DA9], 4
    jb short .branch_96
    test byte [ebp - 0x1c], 1
    je short .branch_96
    test byte [ebp - 0x10], 1
    jne short .branch_96
.branch_6e:
    test esi, esi
    je short .branch_83
    mov edx, dword [ebp - 0x10]
    mov ebx, esi
    xor ecx, ecx
    mov eax, edi
    mov cl, byte [ebp - 0xc]
    call FUNCTION_3646C
.branch_83:
    mov dx, word [VOICE_PENDING_FLAGS]
    or dl, 4
    mov word [VOICE_PENDING_FLAGS], dx
    jmp short .branch_104
.branch_96:
    mov eax, dword [ebp - 0x10]
    xor ah, ah
    and al, 0x1f
    test ax, ax
    je short .branch_e6
    mov ecx, 0x20
    sub ecx, eax
    mov eax, ecx
    xor ecx, ecx
    mov cx, ax
    cmp ecx, esi
    jbe short .branch_b6
    mov eax, esi
.branch_b6:
    xor ecx, ecx
    mov cl, byte [ebp - 0xc]
    and eax, strict dword 0xffff
    mov edx, dword [ebp - 0x10]
    mov dword [ebp - 0x18], eax
    mov ebx, eax
    mov eax, edi
    call FUNCTION_3646C
    mov eax, dword [ebp - 0x18]
    mov ecx, dword [ebp - 0x10]
    mov edx, dword [ebp - 0x1c]
    add ecx, eax
    sub esi, eax
    add edx, eax
    add edi, eax
    mov dword [ebp - 0x10], ecx
    mov dword [ebp - 0x1c], edx
.branch_e6:
    cmp esi, 0x20
    jb short .branch_6e
.branch_eb:
    mov ebx, dword [ebp - 0x10]
    xor eax, eax
    mov edx, esi
    mov ax, word [ebp + 8]
    xor ecx, ecx
    push eax
    mov cl, byte [ebp - 0xc]
    mov eax, dword [ebp - 0x1c]
    call FUNCTION_35D18
.branch_104:
    call FUNCTION_35C22
    popfw
    xor eax, eax
.branch_10d:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 4
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
