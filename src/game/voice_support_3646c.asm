bits 32

; Voice support operation at original retail campaign entry 0x3646c; preserve callbacks, port access, flags, and memory-record ordering.
voice_support_3646c:
    push ebp
    mov ebp, esp
    push esi
    sub esp, 0x10
    mov esi, eax
    mov al, cl
    mov ah, cl
    and ah, 0x40
    mov ecx, edx
    mov byte [ebp - 8], ah
    shr edx, 0x10
    xor ah, ah
    mov byte [ebp - 0x14], dl
    mov byte [ebp - 0x10], ah
    test al, 0x80
    je short .branch_28
    mov al, 0x80
    jmp short .branch_2a
.branch_28:
    xor al, al
.branch_2a:
    mov byte [ebp - 0xc], al
    pushfw
    cli
    call FUNCTION_35BFB
.branch_35:
    test ebx, ebx
    je near .branch_cb
    xor eax, eax
    mov edx, 0x44
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0x14]
    mov ax, word [VOICE_DATA_PORT]
    call WRITE_PORT_BYTE
    inc byte [ebp - 0x14]
.branch_64:
    xor eax, eax
    mov edx, 0x43
    mov ax, word [VOICE_REGISTER_PORT]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32E8]
    mov dx, cx
    inc esi
    call FUNCTION_25F7E
    mov al, byte [esi - 1]
    mov dl, byte [ebp - 8]
    mov ah, byte [ebp - 0xc]
    inc ecx
    xor ah, al
    test dl, dl
    je short .branch_a7
    cmp byte [ebp - 0x10], 0
    je short .branch_a1
    mov al, ah
.branch_a1:
    xor byte [ebp - 0x10], 1
    jmp short .branch_a9
.branch_a7:
    mov al, ah
.branch_a9:
    xor edx, edx
    mov dl, al
    xor eax, eax
    mov ax, word [STATE_32EC]
    call WRITE_PORT_BYTE
    dec ebx
    je near .branch_35
    test cx, cx
    jne short .branch_64
    jmp near .branch_35
.branch_cb:
    call FUNCTION_35C22
    popfw
    lea esp, [ebp - 4]
    pop esi
    pop ebp
    ret
