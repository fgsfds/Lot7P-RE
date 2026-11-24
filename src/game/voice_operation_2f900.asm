bits 32

; Voice runtime operation at the original retail campaign entry 0x2f900; retain flags, record fields, and callback ordering.
voice_operation_2f900:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edi, eax
    imul esi, eax, 0xdd
    add esi, strict dword VOICE_RECORDS
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov ax, word [esi]
    xor ah, ah
    and al, 3
    cmp ax, strict word 2
    jne short .branch_5e
    xor edx, edx
    mov dx, word [esi + 0x2e]
    lea eax, [edx*4]
    add eax, edx
    mov eax, dword [nosplit esi + eax*2 + 0x43]
    mov dl, byte [esi + 2]
    test dl, 1
    jne short .branch_4b
    call VOICE_HELPER_35A80
.branch_4b:
    mov ecx, 0xa
    mov ebx, 0xb
    mov edx, eax
    mov eax, edi
    call WRITE_VOICE_ADDRESSES
.branch_5e:
    mov dh, byte [esi + 0x3e]
    and dh, 0xfc
    mov eax, edi
    mov byte [esi + 0x3e], dh
    mov edx, 1
    call UPDATE_VOICE_CONTROL
    mov bl, byte [esi]
    and bl, 0xfc
    mov bh, bl
    or bh, 1
    mov byte [esi], bh
    call VOICE_LEAVE_CRITICAL
    popfw
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
