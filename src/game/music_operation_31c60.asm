bits 32

; Music runtime operation at original retail campaign entry 0x31c60; preserve channel fields, callbacks, and record ordering.
music_operation_31c60:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 4
    mov dword [ebp - 0x14], eax
    mov edi, edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ecx, MUSIC_CHANNELS
    xor esi, esi
    jmp near .branch_9b
.branch_23:
    test byte [ecx + 0x13], 1
    je short .branch_97
    mov dl, byte [ecx + 0x1d]
    cmp dl, byte [ebp - 0x14]
    jne short .branch_97
    xor edx, edx
    mov dx, word [ecx + 8]
    imul edx, edi
    sar edx, 0xa
    mov word [ecx + 0xa], dx
    mov edx, dword [ecx]
    cmp byte [edx + 0x47], 0
    jne short .branch_52
    cmp byte [eax + STATE_F5B47], 0
    je short .branch_61
.branch_52:
    mov ebx, dword [ebp - 0x14]
    mov edx, 1
    mov eax, esi
    call MUSIC_OPERATION_320B4
.branch_61:
    xor eax, eax
    mov edx, esi
    mov ax, word [STATE_32E4]
    call FUNCTION_23642
    xor eax, eax
    mov edx, 1
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    xor eax, eax
    mov dx, word [ecx + 0xa]
    mov ax, word [STATE_32E8]
    add edx, edx
    call FUNCTION_25F7E
.branch_97:
    inc esi
    add ecx, 0x21
.branch_9b:
    xor ebx, ebx
    mov bx, word [STATE_F5DA0]
    mov edx, dword [ebp - 0x14]
    lea eax, [edx*8]
    add eax, edx
    add eax, eax
    cmp esi, ebx
    jb near .branch_23
    mov word [eax + STATE_F5B3E], di
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x10]
    pop edi
    pop esi
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
