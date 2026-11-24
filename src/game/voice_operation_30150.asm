bits 32

; Voice runtime operation at the original retail campaign entry 0x30150; retain flags, record fields, and callback ordering.
voice_operation_30150:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x14
    mov dword [ebp - 0x1c], eax
    imul esi, eax, 0xdd
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    call FUNCTION_3608C
    add esi, strict dword VOICE_RECORDS
    test eax, eax
    je near .branch_2e3
    test byte [esi + 2], 8
    setne al
    mov byte [ebp - 0x18], al
    mov ebx, dword [esi + 0x20]
    cmp ebx, dword [esi + 0x32]
    jbe short .branch_45
    mov edi, ebx
    jmp short .branch_48
.branch_45:
    mov edi, dword [esi + 0x1c]
.branch_48:
    mov ecx, dword [esi + 0x32]
    mov eax, dword [esi + 0x24]
    mov edx, dword [esi + 0x28]
    sub edi, ecx
    sub eax, edx
    cmp edi, eax
    jbe short .branch_5b
    mov edi, eax
.branch_5b:
    cmp byte [ebp - 0x18], 0
    je short .branch_63
    add edi, edi
.branch_63:
    mov ebx, dword [esi + 0xc]
    cmp edi, ebx
    jbe short .branch_6c
    mov edi, ebx
.branch_6c:
    xor edx, edx
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    mov edx, dword [esi + 0x32]
    mov dword [ebp - 0x24], edx
    mov dword [nosplit esi + eax*2 + 0x43], edx
    cmp byte [ebp - 0x18], 0
    je short .branch_92
    mov eax, edi
    shr eax, 1
    mov dword [ebp - 0x20], eax
.branch_92:
    mov bl, byte [esi]
    and bl, 0xe7
    mov eax, dword [ebp - 0x1c]
    mov bh, bl
    mov cl, byte [ebp - 0x18]
    or bh, 8
    mov word [ACTIVE_VOICE_COUNT], ax
    mov byte [esi], bh
    test cl, cl
    je near .branch_172
    xor ebx, ebx
    xor edx, edx
    xor eax, eax
    mov dx, word [ebp - 0x20]
    mov ax, word [ebp - 0x1c]
    mov bl, byte [VOICE_RUNTIME_FLAG_0]
    call VOICE_OPERATION_300C4
    cmp byte [VOICE_RUNTIME_FLAG_0], 0
    je short .branch_d9
    mov eax, dword [esi + 0x3a]
    jmp short .branch_db
.branch_d9:
    xor eax, eax
.branch_db:
    mov edx, dword [ebp - 0x24]
    mov ecx, dword [ebp - 0x20]
    mov ebx, dword [esi + 0x1c]
    add edx, ecx
    mov dword [ebp - 0x28], eax
    cmp edx, ebx
    jb short .branch_12f
    mov edx, dword [esi + 0x14]
    mov edx, dword [edx]
    add edx, ecx
    lea ebx, [edx - 1]
    test byte [esi + 3], 0x80
    je short .branch_10d
    mov dl, byte [ebx]
    xor dl, 0x80
    add eax, dword [esi + 0x18]
    and edx, strict dword 0xff
    jmp short .branch_116
.branch_10d:
    mov ecx, dword [esi + 0x18]
    xor edx, edx
    add eax, ecx
    mov dl, byte [ebx]
.branch_116:
    dec eax
    call VOICE_HELPER_363EC
    dec ebx
    xor edx, edx
    mov eax, dword [esi + 0x18]
    mov dl, byte [ebx]
    add eax, dword [ebp - 0x28]
    sub eax, 2
    call VOICE_HELPER_363EC
.branch_12f:
    push 1
    mov ebx, dword [ebp - 0x24]
    mov eax, dword [ebp - 0x28]
    xor ecx, ecx
    mov edx, dword [ebp - 0x20]
    mov cl, byte [esi + 3]
    add ebx, eax
    mov eax, dword [esi + 0x14]
    call FUNCTION_35DCC
    cmp byte [VOICE_RUNTIME_FLAG_0], 0
    je short .branch_166
    xor edx, edx
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    or byte [nosplit esi + eax*2 + 0x4b], 1
.branch_166:
    xor byte [VOICE_RUNTIME_FLAG_0], 1
    jmp near .branch_1f3
.branch_172:
    mov eax, dword [esi + 0x14]
    mov ebx, edi
    mov edx, dword [esi + 4]
    mov eax, dword [eax]
    call FUNCTION_255C1
    mov eax, dword [ebp - 0x24]
    mov edx, dword [esi + 0x1c]
    add eax, edi
    cmp eax, edx
    jb short .branch_1cb
    mov eax, dword [esi + 0x14]
    mov eax, dword [eax]
    add eax, edi
    mov cl, byte [esi + 3]
    lea ebx, [eax - 1]
    test cl, 0x80
    je short .branch_1ad
    mov al, byte [ebx]
    xor edx, edx
    xor al, 0x80
    mov dl, al
    mov eax, dword [esi + 0x18]
    dec eax
    jmp short .branch_1b5
.branch_1ad:
    mov eax, dword [esi + 0x18]
    xor edx, edx
    dec eax
    mov dl, byte [ebx]
.branch_1b5:
    call VOICE_HELPER_363EC
    mov eax, dword [esi + 0x18]
    xor edx, edx
    sub eax, 2
    mov dl, byte [ebx - 1]
    dec ebx
    call VOICE_HELPER_363EC
.branch_1cb:
    push 1
    mov ebx, dword [ebp - 0x24]
    mov edx, edi
    xor ecx, ecx
    mov eax, dword [esi + 0x14]
    mov cl, byte [esi + 3]
    call FUNCTION_35DCC
    xor edx, edx
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    or byte [nosplit esi + eax*2 + 0x4b], 1
.branch_1f3:
    cmp byte [VOICE_RUNTIME_FLAG_0], 0
    jne near .branch_2e6
    mov ebx, dword [esi + 4]
    add ebx, edi
    mov ecx, dword [esi + 0xc]
    mov dword [esi + 4], ebx
    sub ecx, edi
    mov eax, dword [esi + 0x36]
    mov dword [esi + 0xc], ecx
    add eax, edi
    mov edx, dword [esi + 0xc]
    mov dword [esi + 0x36], eax
    test edx, edx
    jne short .branch_231
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    or byte [nosplit esi + eax*2 + 0x4b], 2
.branch_231:
    cmp byte [ebp - 0x18], 0
    je short .branch_23a
    mov edi, dword [ebp - 0x20]
.branch_23a:
    mov ebx, dword [esi + 0x32]
    mov edx, dword [esi + 0x1c]
    xor eax, eax
    add ebx, edi
    mov ax, word [esi + 0xa]
    sub edx, ebx
    mov dword [esi + 0x32], ebx
    cmp edx, eax
    jb short .branch_256
    cmp eax, dword [esi + 0x36]
    jbe short .branch_25e
.branch_256:
    mov eax, dword [esi + 0x1c]
    cmp eax, dword [esi + 0x32]
    jne short .branch_287
.branch_25e:
    mov eax, dword [esi + 0x32]
    cmp eax, dword [esi + 0x1c]
    jne short .branch_26c
    mov eax, dword [esi + 0x18]
    mov dword [esi + 0x32], eax
.branch_26c:
    xor edx, edx
    mov dx, word [esi + 0x30]
    lea eax, [edx*4]
    add eax, edx
    or byte [nosplit esi + eax*2 + 0x4b], 4
    mov dword [esi + 0x36], 0
.branch_287:
    mov eax, dword [esi + 0x28]
    xor edx, edx
    add eax, edi
    mov dx, word [esi + 0x30]
    mov dword [esi + 0x28], eax
    lea eax, [edx*4]
    add eax, edx
    mov dword [nosplit esi + eax*2 + 0x47], edi
    mov dx, word [esi + 0x30]
    inc edx
    mov word [esi + 0x30], dx
    cmp dx, 0xf
    jne short .branch_2b7
    mov word [esi + 0x30], 0
.branch_2b7:
    test byte [esi + 2], 2
    jne short .branch_2e6
    test byte [esi], 4
    je short .branch_2cc
    mov eax, dword [ebp - 0x1c]
    call VOICE_OPERATION_2FF04
    jmp short .branch_2e6
.branch_2cc:
    mov ax, word [esi]
    xor ah, ah
    and al, 3
    cmp ax, strict word 3
    je short .branch_2e6
    mov eax, dword [ebp - 0x1c]
    call VOICE_OPERATION_30038
    jmp short .branch_2e6
.branch_2e3:
    or byte [esi], 0x10
.branch_2e6:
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
    nop
