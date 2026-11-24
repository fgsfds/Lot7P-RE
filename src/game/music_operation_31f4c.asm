bits 32

; Music runtime operation at original retail campaign entry 0x31f4c; preserve channel fields, callbacks, and record ordering.
music_operation_31f4c:
    dd CODE_BASE + .branch_9a
    dd CODE_BASE + .branch_7f
    dd CODE_BASE + .branch_8b
    dd CODE_BASE + .branch_8f
.branch_10:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov ebx, MUSIC_CHANNELS
    xor esi, esi
    jmp near .branch_131
.branch_24:
    test byte [ebx + 0x13], 1
    je near .branch_12d
    mov eax, dword [ebx]
    cmp byte [eax + 0x47], 0
    jne short .branch_52
    xor eax, eax
    mov al, byte [ebx + 0x1d]
    lea ecx, [eax*8]
    add ecx, eax
    cmp byte [nosplit ecx*2 + STATE_F5B47], 0
    je near .branch_12d
.branch_52:
    mov edx, dword [ebx + 0xa]
    xor eax, eax
    sar edx, 0x10
    mov al, byte [ebx + 0x17]
    imul eax, edx
    xor ecx, ecx
    mov cl, byte [ebx + 0x1a]
    xor edx, edx
    div ecx
    mov ecx, eax
    mov al, byte [ebx + 0x19]
    cmp al, 3
    ja short .branch_9a
    and eax, strict dword 0xff
    jmp dword cs:[eax*4 + CODE_31F3C]
.branch_7f:
    mov eax, dword [ebx + 0xa]
    sar eax, 0x10
    sub eax, ecx
    mov ecx, eax
    jmp short .branch_9a
.branch_8b:
    neg ecx
    jmp short .branch_9a
.branch_8f:
    mov eax, dword [ebx + 0xa]
    sar eax, 0x10
    sub eax, ecx
    imul ecx, eax, -1
.branch_9a:
    cmp byte [ebx + 0x18], 0
    je short .branch_cd
    mov eax, dword [ebx]
    cmp byte [eax + 0x45], 0
    je short .branch_cd
    xor edx, edx
    mov dl, byte [eax + 0x45]
    mov al, byte [ebx + 0x18]
    movzx edi, al
    sub edx, edi
    imul edx, ecx
    dec al
    mov byte [ebx + 0x18], al
    mov eax, dword [ebx]
    xor ecx, ecx
    mov cl, byte [eax + 0x45]
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov ecx, eax
.branch_cd:
    xor eax, eax
    mov edx, esi
    mov ax, word [STATE_32E4]
    call FUNCTION_23642
    xor eax, eax
    mov edx, 1
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    mov dx, word [ebx + 0xa]
    xor eax, eax
    add edx, ecx
    mov ax, word [STATE_32E8]
    add edx, edx
    call FUNCTION_25F7E
    mov dh, byte [ebx + 0x17]
    inc dh
    mov cl, byte [ebx + 0x1a]
    mov byte [ebx + 0x17], dh
    cmp dh, cl
    jb short .branch_12d
    xor edx, edx
    mov dl, byte [ebx + 0x19]
    inc edx
    mov ecx, 4
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov byte [ebx + 0x17], 0
    mov byte [ebx + 0x19], dl
.branch_12d:
    inc esi
    add ebx, 0x21
.branch_131:
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    cmp esi, eax
    jb near .branch_24
    xor eax, eax
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
