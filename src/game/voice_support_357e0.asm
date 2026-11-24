bits 32

; Voice support operation at original retail campaign entry 0x357e0; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_357e0:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    push esi
    push edi
    pushfw
    cli
    mov ax, word [VOICE_CRITICAL_DEPTH]
    inc word [VOICE_CRITICAL_DEPTH]
    xor edi, edi
    xor esi, esi
.branch_1c:
    call FUNCTION_357A4
    mov ebx, eax
    test eax, eax
    jne short .branch_37
    mov cx, word [VOICE_PENDING_FLAGS]
    test cl, 4
    je near .branch_27c
.branch_37:
    test bl, 0x80
    jne short .branch_4a
    mov ax, word [VOICE_PENDING_FLAGS]
    test al, 4
    je near .branch_fd
.branch_4a:
    xor eax, eax
    mov edx, 0x41
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 0x40
    jne short .branch_79
    mov dx, word [VOICE_PENDING_FLAGS]
    test dl, 4
    je short .branch_b6
.branch_79:
    mov cx, word [VOICE_PENDING_FLAGS]
    and cl, 0xfb
    mov word [VOICE_PENDING_FLAGS], cx
    cmp dword [VOICE_CALLBACK_SLOT_0], 0
    je short .branch_b6
    mov eax, 1
    call dword [VOICE_CALLBACK_SLOT_0]
    test eax, eax
    jne short .branch_b6
    cmp dword [VOICE_CALLBACK_SLOT_1], 0
    je short .branch_b6
    mov eax, 1
    call dword [VOICE_CALLBACK_SLOT_1]
.branch_b6:
    xor eax, eax
    mov edx, 0x49
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    test al, 0x40
    je short .branch_fd
    cmp dword [VOICE_CALLBACK_SLOT_0], 0
    je short .branch_fd
    xor eax, eax
    call dword [VOICE_CALLBACK_SLOT_0]
    test eax, eax
    jne short .branch_fd
    cmp dword [VOICE_CALLBACK_SLOT_1], 0
    je short .branch_fd
    call dword [VOICE_CALLBACK_SLOT_1]
.branch_fd:
    test bl, 4
    je short .branch_157
    xor eax, eax
    mov edx, 0x45
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, dword [VOICE_RUNTIME_STATUS]
    mov ax, word [VOICE_DATA_PORT]
    and dl, 0xfb
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, dword [VOICE_RUNTIME_STATUS]
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    cmp dword [STATE_3318], 0
    je short .branch_157
    call dword [STATE_3318]
    test eax, eax
    je short .branch_157
    xor eax, eax
    mov dword [STATE_3318], eax
.branch_157:
    test bl, 8
    je short .branch_1b2
    xor eax, eax
    mov edx, 0x45
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, dword [VOICE_RUNTIME_STATUS]
    mov ax, word [VOICE_DATA_PORT]
    and dl, 0xf7
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, dword [VOICE_RUNTIME_STATUS]
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    cmp dword [STATE_331C], 0
    je short .branch_1b2
    call dword [STATE_331C]
    test eax, eax
    je short .branch_1b2
    xor ecx, ecx
    mov dword [STATE_331C], ecx
.branch_1b2:
    test bl, 0x60
    je near .branch_1c
.branch_1bb:
    cli
    xor eax, eax
    mov edx, 0x8f
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [VOICE_DATA_PORT]
    call FUNCTION_23650
    mov ch, al
    mov al, ch
    and al, 0xc0
    cmp al, 0xc0
    je near .branch_1c
    mov al, ch
    mov ebx, 1
    and al, 0x1f
    xor edx, edx
    mov cl, al
    mov dl, al
    shl ebx, cl
    test ch, 0x80
    jne short .branch_237
    test edi, ebx
    je short .branch_20b
    mov eax, ebx
    not eax
    and edi, eax
    jmp short .branch_237
.branch_20b:
    cmp dword [VOICE_CALLBACK_SLOT_2], 0
    je short .branch_220
    mov eax, edx
    call dword [VOICE_CALLBACK_SLOT_2]
    test eax, eax
    jne short .branch_235
.branch_220:
    cmp dword [VOICE_CALLBACK_SLOT_3], 0
    je short .branch_237
    mov eax, edx
    call dword [VOICE_CALLBACK_SLOT_3]
    test eax, eax
    je short .branch_237
.branch_235:
    or edi, ebx
.branch_237:
    test ch, 0x40
    jne short .branch_272
    test esi, ebx
    je short .branch_246
    not ebx
    and esi, ebx
    jmp short .branch_272
.branch_246:
    cmp dword [STATE_3310], 0
    je short .branch_25b
    mov eax, edx
    call dword [STATE_3310]
    test eax, eax
    jne short .branch_270
.branch_25b:
    cmp dword [STATE_3314], 0
    je short .branch_272
    mov eax, edx
    call dword [STATE_3314]
    test eax, eax
    je short .branch_272
.branch_270:
    or esi, ebx
.branch_272:
    call FUNCTION_357A4
    jmp near .branch_1bb
.branch_27c:
    mov ax, word [VOICE_CRITICAL_DEPTH]
    dec word [VOICE_CRITICAL_DEPTH]
    popfw
    lea esp, [ebp - 0x14]
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
