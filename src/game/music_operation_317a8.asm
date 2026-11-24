bits 32

; Music runtime operation at original retail campaign entry 0x317a8; preserve channel fields, callbacks, and record ordering.
music_operation_317a8:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x14
    mov ecx, eax
    pushfw
    cli
    mov ebx, ecx
    call VOICE_ENTER_CRITICAL
    mov eax, ebx
    shl eax, 5
    add eax, ebx
    mov ebx, MUSIC_CHANNELS
    add ebx, eax
    movzx esi, byte [ebx + 0x1d]
    lea eax, [esi*8]
    add eax, esi
    mov esi, STATE_F5B3C
    add eax, eax
    add esi, eax
    mov ax, word [esi + 4]
    mov dword [ebp - 0x14], eax
    cmp byte [MUSIC_RUNTIME_FLAG], 0
    je short .branch_81
    xor eax, eax
    mov al, byte [ebx + 0x1c]
    mov al, byte [eax + STATE_3468]
    and eax, strict dword 0xff
    mov dword [ebp - 0x24], eax
    xor eax, eax
    mov ax, word [ebp - 0x14]
    mov eax, dword [nosplit eax*2 + STATE_F5D7A]
    mov edi, dword [ebp - 0x24]
    sar eax, 0x10
    imul eax, edi
    mov dl, byte [edx + STATE_3468]
    and edx, strict dword 0xff
    jmp short .branch_aa
.branch_81:
    xor eax, eax
    mov ax, word [ebp - 0x14]
    mov eax, dword [nosplit eax*2 + STATE_F5D7A]
    sar eax, 0x10
    mov dword [ebp - 0x24], eax
    xor eax, eax
    mov al, byte [ebx + 0x1c]
    mov edi, dword [ebp - 0x24]
    add eax, strict dword 0x80
    imul eax, edi
    add edx, strict dword 0x80
.branch_aa:
    imul edx, eax
    mov edi, 0xfe01
    mov eax, edx
    sar edx, 0x1f
    idiv edi
    mov word [ebx + 0x11], ax
    mov eax, dword [ebx]
    cmp byte [eax + 0x44], 0
    jne short .branch_cb
    cmp byte [esi + 0xe], 0
    je short .branch_d7
.branch_cb:
    xor edx, edx
    mov eax, ecx
    mov dl, byte [ebx + 0x1d]
    call FUNCTION_3221C
.branch_d7:
    xor eax, eax
    mov edx, ecx
    mov ax, word [STATE_32E4]
    call FUNCTION_23642
    mov edx, 0xd
    mov cl, byte [ebx + 0x15]
    xor eax, eax
    and cl, 0x47
    mov ax, word [STATE_32E6]
    mov byte [ebx + 0x15], cl
    call FUNCTION_23642
    xor eax, eax
    mov edx, 3
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
    call FUNCTION_35B89
    xor eax, eax
    mov edx, 3
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
    xor eax, eax
    mov edx, 0x89
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor eax, eax
    mov ax, word [STATE_32E8]
    call FUNCTION_35C58
    sar eax, 4
    movzx esi, byte [ebx + 0x1b]
    mov ch, byte [ebx + 0x16]
    mov dword [ebp - 0x20], eax
    test ch, ch
    jne near .branch_1c4
    mov al, byte [ebx + 0x1f]
    cmp al, byte [ebx + 0x20]
    je short .branch_1ad
    cmp esi, 3
    jne short .branch_179
    mov eax, dword [ebx]
    test byte [eax + 0x48], 0x20
    je short .branch_179
    test byte [ebx + 0x13], 2
    jne short .branch_1ad
.branch_179:
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebx + 0x1f]
    mov al, byte [ebx + 0x20]
    mov ecx, edx
    mov edx, dword [ebp - 0x20]
    sub ecx, eax
    shl eax, 4
    sub edx, eax
    shl edx, 0xa
    shl ecx, 4
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov dword [ebx + 4], eax
    test eax, eax
    jge short .branch_1ab
    imul eax, eax, -1
    mov dword [ebx + 4], eax
    jmp short .branch_1b4
.branch_1ab:
    jne short .branch_1b4
.branch_1ad:
    mov dword [ebx + 4], 0x400
.branch_1b4:
    cmp dword [ebx + 4], strict dword 0x400
    jle short .branch_1c4
    mov dword [ebx + 4], 0x400
.branch_1c4:
    test esi, esi
    jne short .branch_1eb
    mov eax, dword [ebx]
    xor edx, edx
    mov dl, byte [eax + 0x3c]
    xor eax, eax
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov ecx, 0xff
    xor edx, edx
    div ecx
    mov dword [ebp - 0x1c], esi
    mov ecx, eax
    jmp near .branch_2a1
.branch_1eb:
    cmp esi, 6
    jl short .branch_214
    mov edx, dword [ebx]
    mov dl, byte [edx + 0x41]
    xor eax, eax
    and edx, strict dword 0xff
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov ecx, 0xff
    xor edx, edx
    div ecx
    mov ecx, eax
    jmp near .branch_29e
.branch_214:
    cmp esi, 3
    jne short .branch_26c
    mov eax, dword [ebx]
    test byte [eax + 0x48], 0x20
    je short .branch_26c
    test byte [ebx + 0x13], 2
    je short .branch_245
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebx + 0x1e]
    mov ax, word [ebx + 0x11]
    imul eax, edx
    mov ecx, 0xff
    xor edx, edx
    div ecx
    mov dword [ebp - 0x1c], eax
    mov ecx, eax
    jmp short .branch_2a1
.branch_245:
    mov al, byte [esi + eax + 0x3c]
    xor edi, edi
    and eax, strict dword 0xff
    mov di, word [ebx + 0x11]
    imul eax, edi
    mov ecx, 0xff
    xor edx, edx
    div ecx
    mov ecx, eax
    xor eax, eax
    mov al, byte [ebx + 0x1e]
    imul eax, edi
    jmp short .branch_295
.branch_26c:
    mov edi, dword [ebx]
    xor eax, eax
    xor edx, edx
    mov al, byte [edi + esi + 0x3c]
    mov dx, word [ebx + 0x11]
    imul eax, edx
    mov ecx, 0xff
    mov dword [ebp - 0x24], edx
    xor edx, edx
    div ecx
    mov ecx, eax
    xor eax, eax
    mov al, byte [edi + esi + 0x3b]
    imul eax, dword [ebp - 0x24]
.branch_295:
    xor edx, edx
    mov edi, 0xff
    div edi
.branch_29e:
    mov dword [ebp - 0x1c], eax
.branch_2a1:
    cmp ecx, 5
    jae short .branch_2ab
    mov ecx, 5
.branch_2ab:
    cmp dword [ebp - 0x1c], 5
    jae short .branch_2b8
    mov dword [ebp - 0x1c], 5
.branch_2b8:
    mov edi, dword [ebp - 0x1c]
    mov eax, ecx
    mov edx, dword [ebx + 4]
    sub eax, edi
    imul eax, edx
    lea edx, [eax + 0x200]
    mov eax, edx
    sar edx, 0x1f
    shl edx, 0xa
    db 0x1b, 0xc2 ; sbb eax, edx (original register encoding)
    sar eax, 0xa
    lea edx, [edi + eax]
    mov dword [ebp - 0x18], edx
    cmp edx, strict dword 0xfb
    jbe short .branch_2ef
    mov dword [ebp - 0x18], 0xfb
    jmp short .branch_2fb
.branch_2ef:
    cmp edx, 5
    jae short .branch_2fb
    mov dword [ebp - 0x18], 5
.branch_2fb:
    shr dword [ebp - 0x20], 4
    mov eax, dword [ebp - 0x18]
    mov edx, dword [ebp - 0x20]
    cmp eax, edx
    jae short .branch_34c
    or byte [ebx + 0x15], 0x40
    xor eax, eax
    mov edx, 7
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0x18]
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
    xor eax, eax
    mov edx, 8
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0x20]
    jmp short .branch_399
.branch_34c:
    jbe short .branch_3a4
    cmp esi, 3
    jle short .branch_358
    mov dword [ebp - 0x18], edx
    jmp short .branch_3a4
.branch_358:
    and byte [ebx + 0x15], 0xbf
    xor eax, eax
    mov edx, 7
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0x20]
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
    xor eax, eax
    mov edx, 8
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0x18]
.branch_399:
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
.branch_3a4:
    mov eax, dword [ebp - 0x18]
    cmp eax, dword [ebp - 0x20]
    je short .branch_3d9
    mov al, byte [ebp - 0x1c]
    mov byte [ebx + 0x20], al
    xor eax, eax
    mov edx, 6
    mov ax, word [STATE_32E6]
    mov byte [ebx + 0x1f], cl
    call FUNCTION_23642
    xor eax, eax
    mov edx, 0x43
    mov ax, word [STATE_32EA]
    call FUNCTION_23642
.branch_3d9:
    mov al, byte [ebx + 0x1b]
    mov dl, byte [ebx + 0x15]
    inc al
    or dl, 0x20
    mov byte [ebx + 0x16], al
    mov byte [ebx + 0x15], dl
    xor eax, eax
    mov edx, 0xd
    mov ax, word [STATE_32E6]
    call FUNCTION_23642
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32EA]
    mov dl, byte [ebx + 0x15]
    call FUNCTION_23642
    call FUNCTION_35B89
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32EA]
    mov dl, byte [ebx + 0x15]
    call FUNCTION_23642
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
