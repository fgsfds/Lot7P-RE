bits 32

; Music driver operation at original retail campaign entry 0x33a80; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_33a80:
    push ebp
    mov ebp, esp
    push ecx
    push esi
    push edi
    sub esp, 0x10
    mov esi, eax
    xor ah, ah
    mov byte [ebp - 0x10], ah
    lea eax, [esi*4]
    mov ecx, dword [eax + STATE_30E4]
    test ecx, ecx
    je near .branch_d2
    shl ebx, 7
    add edx, ebx
    sub edx, strict dword 0x2000
    imul edx, ecx
    test edx, edx
    jge short .branch_3e
    mov bl, 1
    neg edx
    mov byte [ebp - 0x10], bl
.branch_3e:
    mov ecx, 0x2000
    mov ebx, edx
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    sar ebx, 0xd
    mov ecx, 0xc
    mov dword [ebp - 0x18], edx
    mov eax, ebx
    xor edx, edx
    div ecx
    mov eax, 0xc
    mov edi, edx
    lea ecx, [ebx + 1]
    mov dword [ebp - 0x14], eax
    xor edx, edx
    mov eax, ecx
    div dword [ebp - 0x14]
    mov dword [ebp - 0x1c], edx
    mov dword [ebp - 0x14], 0xc
    mov eax, ebx
    mov ebx, dword [ebp - 0x14]
    xor edx, edx
    div ebx
    mov ebx, eax
    mov eax, 0xc
    xor edx, edx
    mov dword [ebp - 0x14], eax
    mov eax, ecx
    div dword [ebp - 0x14]
    mov cl, bl
    mov ebx, dword [edi*4 + STATE_30B0]
    mov edx, dword [ebp - 0x1c]
    shl ebx, cl
    mov cl, al
    mov eax, dword [edx*4 + STATE_30B0]
    shl eax, cl
    mov edi, dword [ebp - 0x18]
    sub eax, ebx
    imul eax, edi
    shr eax, 0xd
    mov cl, byte [ebp - 0x10]
    add ebx, eax
    test cl, cl
    je short .branch_d7
    mov eax, 0x100000
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov ebx, eax
    jmp short .branch_d7
.branch_d2:
    mov ebx, 0x400
.branch_d7:
    mov edx, ebx
    mov eax, esi
    call FUNCTION_31C60
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
