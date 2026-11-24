bits 32

; Runtime platform operation at original retail campaign entry 0x36bac; retain registers, port I/O, records, and error paths.
runtime_platform_36bac:
    push ebp
    mov ebp, esp
    push esi
    sub esp, 0xc
    mov esi, ebx
    mov word [ebp - 0x10], cx
    mov ebx, eax
    shl ebx, 4
    add ebx, eax
    add ebx, strict dword STATE_F5F7C
    mov ax, word [ebx + 0xf]
    xor ah, ah
    and al, 3
    or esi, eax
    cmp word [ebx + 0xf], 4
    jb short .branch_5f
    test dl, 1
    je short .branch_31
    inc edx
.branch_31:
    sub edx, 2
    mov eax, edx
    shr eax, 1
    mov byte [ebp - 8], al
    xor eax, eax
    shr edx, 9
    mov ax, word [ebp + 8]
    mov ch, dl
    mov edx, eax
    sar eax, 9
    sar edx, 1
    mov cl, al
    mov ah, byte [ebp - 0x10]
    mov byte [ebp - 0xc], dl
    test ah, 1
    je short .branch_7d
    or cl, 0x80
    jmp short .branch_7d
.branch_5f:
    mov al, dl
    dec al
    mov byte [ebp - 8], al
    mov al, byte [ebp + 8]
    dec edx
    mov byte [ebp - 0xc], al
    xor eax, eax
    shr edx, 8
    mov ax, word [ebp + 8]
    mov ch, dl
    sar eax, 8
    mov cl, al
.branch_7d:
    xor edx, edx
    pushfw
    cli
    mov dl, byte [ebx]
    xor eax, eax
    mov ax, word [ebx + 9]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, si
    mov ax, word [ebx + 0xb]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [ebx + 0xd]
    xor edx, edx
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 0xc]
    mov ax, word [ebx + 5]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, cl
    mov ax, word [ebx + 5]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dx, word [ebp - 0x10]
    mov al, byte [ebx + 2]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov ax, word [ebx + 0xd]
    xor edx, edx
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, byte [ebp - 8]
    mov ax, word [ebx + 7]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, ch
    mov ax, word [ebx + 7]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [ebx + 1]
    xor eax, eax
    mov ax, word [ebx + 9]
    call WRITE_PORT_BYTE
    popfw
    lea esp, [ebp - 4]
    pop esi
    pop ebp
    ret 4
    lea eax, [byte eax + 0]
