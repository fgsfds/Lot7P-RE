bits 32

; Music runtime operation at original retail campaign entry 0x31ddc; preserve channel fields, callbacks, and record ordering.
music_operation_31ddc:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x10
    mov dword [ebp - 0x20], eax
    test edx, edx
    jne short .branch_16
    mov dword [ebp - 0x14], edx
    jmp short .branch_39
.branch_16:
    mov ecx, edx
    shl ecx, 4
    sub ecx, edx
    add ecx, ecx
    mov edx, ecx
    mov eax, ecx
    sar edx, 0x1f
    shl edx, 7
    db 0x1b, 0xc2 ; sbb eax, edx (original register encoding)
    sar eax, 7
    add eax, 2
    mov ebx, 0xc8
    mov dword [ebp - 0x14], eax
.branch_39:
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, dword [ebp - 0x20]
    lea ecx, [eax*8]
    add ecx, eax
    mov edi, STATE_F5B3C
    add ecx, ecx
    add edi, ecx
    xor eax, eax
    mov byte [edi + 0xd], 0
    xor esi, esi
    mov al, byte [edi + 0xb]
    mov byte [edi + 0xc], bl
    mov dword [ebp - 0x1c], eax
    mov al, byte [ebp - 0x14]
    mov ecx, MUSIC_CHANNELS
    mov byte [edi + 0xb], al
    jmp near .branch_140
.branch_77:
    test byte [ecx + 0x13], 1
    je near .branch_13c
    mov dl, byte [ebp - 0x20]
    cmp dl, byte [ecx + 0x1d]
    jne near .branch_13c
    cmp dword [ebp - 0x1c], 0
    jne short .branch_9b
    mov eax, dword [ecx]
    cmp byte [eax + 0x47], 0
    je short .branch_a2
.branch_9b:
    mov eax, 1
    jmp short .branch_a4
.branch_a2:
    xor eax, eax
.branch_a4:
    mov edx, eax
    cmp dword [ebp - 0x14], 0
    jne short .branch_b4
    mov eax, dword [ecx]
    cmp byte [eax + 0x47], 0
    je short .branch_bb
.branch_b4:
    mov eax, 1
    jmp short .branch_bd
.branch_bb:
    xor eax, eax
.branch_bd:
    test edx, edx
    setne dl
    and edx, strict dword 0xff
    mov dword [ebp - 0x18], edx
    test eax, eax
    setne dl
    and edx, strict dword 0xff
    xor edx, dword [ebp - 0x18]
    je short .branch_114
    test eax, eax
    je short .branch_fb
    mov dx, word [STATE_F5D80]
    inc edx
    mov word [STATE_F5D80], dx
    cmp dx, 1
    jne short .branch_fb
    call MUSIC_OPERATION_3208C
    jmp short .branch_114
.branch_fb:
    test eax, eax
    jne short .branch_114
    mov ax, word [STATE_F5D80]
    dec ax
    mov word [STATE_F5D80], ax
    jne short .branch_114
    call MUSIC_OPERATION_320A8
.branch_114:
    mov eax, dword [ecx]
    cmp byte [eax + 0x47], 0
    jne short .branch_122
    cmp byte [edi + 0xb], 0
    je short .branch_13c
.branch_122:
    mov edx, dword [ebp - 0x14]
    mov ebx, dword [ebp - 0x20]
    test edx, edx
    sete al
    mov edx, eax
    and edx, strict dword 0xff
    mov eax, esi
    call MUSIC_OPERATION_320B4
.branch_13c:
    inc esi
    add ecx, 0x21
.branch_140:
    xor eax, eax
    mov ax, word [STATE_F5DA0]
    cmp esi, eax
    jb near .branch_77
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
