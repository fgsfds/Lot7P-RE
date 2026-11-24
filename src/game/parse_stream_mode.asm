bits 32

; Parse stream mode.
; EAX: mode string. Retain case folding, r/w/a, +/b/t parsing, default translation, and errno behavior.
parse_stream_mode:
    push ebx
    push ecx
    push edx
    push ebp
    mov ebp, esp
    sub esp, 4
    mov edx, eax
    xor eax, eax
    mov al, byte [edx]
    xor ebx, ebx
    call LOWERCASE_BYTE
    mov byte [ebp - 4], al
    cmp al, 0x72
    je short .branch_37
    cmp al, 0x77
    je short .branch_37
    cmp al, 0x61
    je short .branch_37
    call ERRNO_ADDRESS
    mov dword [eax], 9
    xor eax, eax
    jmp near .branch_ae
.branch_37:
    mov eax, ebx
    or al, 3
    cmp byte [edx + 1], 0x2b
    jne short .branch_61
    mov ebx, eax
    or al, 0x40
    cmp byte [edx + 2], 0x62
    je short .branch_5d
    cmp byte [edx + 2], 0x74
    je short .branch_93
    cmp dword [DEFAULT_STREAM_TRANSLATION], strict dword 0x200
.branch_5b:
    jne short .branch_93
.branch_5d:
    mov ebx, eax
    jmp short .branch_93
.branch_61:
    mov ecx, ebx
    or cl, 0x40
    cmp byte [edx + 1], 0x62
    jne short .branch_79
    mov ebx, ecx
    cmp byte [edx + 2], 0x2b
    jne short .branch_93
    or cl, 3
    jmp short .branch_91
.branch_79:
    cmp byte [edx + 1], 0x74
    jne short .branch_85
    cmp byte [edx + 2], 0x2b
    jmp short .branch_5b
.branch_85:
    cmp dword [DEFAULT_STREAM_TRANSLATION], strict dword 0x200
    jne short .branch_93
.branch_91:
    mov ebx, ecx
.branch_93:
    cmp byte [ebp - 4], 0x77
    jne short .branch_9e
    or bl, 2
    jmp short .branch_ac
.branch_9e:
    cmp byte [ebp - 4], 0x61
    jne short .branch_a9
    or bl, 0x82
    jmp short .branch_ac
.branch_a9:
    or bl, 1
.branch_ac:
    mov eax, ebx
.branch_ae:
    mov esp, ebp
    pop ebp
    pop edx
    pop ecx
    pop ebx
    ret
