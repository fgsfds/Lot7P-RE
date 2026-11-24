bits 32

; Music runtime operation at original retail campaign entry 0x320b4; preserve channel fields, callbacks, and record ordering.
music_operation_320b4:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    push edi
    sub esp, 0x18
    mov dword [ebp - 0x18], edx
    mov edx, ebx
    mov ebx, eax
    shl eax, 5
    add eax, ebx
    mov ebx, MUSIC_CHANNELS
    add ebx, eax
    mov eax, edx
    shl eax, 3
    add eax, edx
    mov ecx, STATE_F5B3C
    add eax, eax
    add ecx, eax
    movzx esi, byte [ecx + 0xb]
    mov eax, dword [ebx]
    test esi, esi
    je short .branch_41
    xor eax, eax
    mov al, byte [ecx + 0xd]
    movzx edi, byte [ecx + 0xc]
    jmp short .branch_51
.branch_41:
    movzx esi, byte [eax + 0x47]
    movzx edi, byte [eax + 0x46]
    mov al, byte [eax + 0x45]
    and eax, strict dword 0xff
.branch_51:
    mov dword [ebp - 0x14], eax
    imul eax, edi, 0x91e
    mov ecx, 0x64
    xor edx, edx
    add eax, strict dword 0x1388
    div ecx
    mov ecx, eax
    lea edi, [eax*4]
    xor edx, edx
    mov eax, 0xb0e9
    div edi
    xor edx, edx
    mov byte [ebx + 0x1a], al
    mov eax, 0xb0e9
    div edi
    add ecx, ecx
    lea eax, [ebx + 0x1a]
    cmp edx, ecx
    seta dl
    and edx, strict dword 0xff
    add byte [eax], dl
    cmp byte [ebx + 0x1a], 0
    jne short .branch_a2
    mov byte [ebx + 0x1a], 1
.branch_a2:
    mov ecx, 0x15
    mov eax, esi
    xor edx, edx
    div ecx
    mov edi, 0xc
    xor edx, edx
    mov ecx, eax
    div edi
    mov dword [ebp - 0x1c], edx
    lea edi, [ecx + 1]
    mov edx, 0xc
    mov eax, edi
    mov dword [ebp - 0x10], edx
    xor edx, edx
    div dword [ebp - 0x10]
    mov eax, 0xc
    mov dword [ebp - 0x20], edx
    mov dword [ebp - 0x10], eax
    xor edx, edx
    mov eax, ecx
    mov ecx, dword [ebp - 0x10]
    div ecx
    mov ecx, eax
    mov eax, 0xc
    xor edx, edx
    mov dword [ebp - 0x10], eax
    mov eax, edi
    div dword [ebp - 0x10]
    mov edx, dword [ebp - 0x1c]
    mov edx, dword [edx*4 + STATE_30B0]
    shl edx, cl
    mov dword [ebp - 0x24], edx
    mov edx, dword [ebp - 0x20]
    mov cl, al
    mov eax, dword [edx*4 + STATE_30B0]
    mov edi, 0x15
    shl eax, cl
    xor edx, edx
    mov ecx, eax
    mov eax, esi
    div edi
    mov eax, dword [ebp - 0x24]
    sub ecx, eax
    mov eax, ecx
    imul eax, edx
    xor edx, edx
    div edi
    mov edx, dword [ebp - 0x24]
    add edx, eax
    xor eax, eax
    mov ax, word [ebx + 0xa]
    imul edx, eax
    xor eax, eax
    shr edx, 0xa
    mov ax, word [ebx + 0xa]
    sub edx, eax
    mov eax, edx
    shr eax, 1
    mov edx, dword [ebp - 0x18]
    mov word [ebx + 0xc], ax
    test edx, edx
    je short .branch_160
    mov byte [ebx + 0x17], 0
    mov al, byte [ebp - 0x14]
    mov byte [ebx + 0x19], 0
    mov byte [ebx + 0x18], al
.branch_160:
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
