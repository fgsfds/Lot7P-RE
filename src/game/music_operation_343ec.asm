bits 32

; Music driver operation at original retail campaign entry 0x343ec; preserve record accesses, callbacks, port I/O, and flag handling.
music_operation_343ec:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    xor ebx, ebx
    mov bl, byte [STATE_F5DAC]
    mov bh, byte [ebx + STATE_32AC]
    mov al, byte [STATE_F5DAC]
    cmp al, byte [STATE_F5DAB]
    jne short .branch_26
    or bh, 0x40
    jmp short .branch_38
.branch_26:
    xor eax, eax
    mov al, byte [STATE_F5DAB]
    mov al, byte [eax + STATE_32AC]
    shl al, 3
    or bh, al
.branch_38:
    xor eax, eax
    mov al, byte [STATE_F5DA9]
    mov dl, byte [STATE_F5DAA]
    mov bl, byte [eax + STATE_32EE]
    cmp al, dl
    jne short .branch_54
    or bl, 0x40
    jmp short .branch_63
.branch_54:
    xor eax, eax
    mov al, dl
    mov al, byte [eax + STATE_32EE]
    shl al, 3
    or bl, al
.branch_63:
    pushfw
    cli
    xor eax, eax
    mov edx, 5
    mov ax, word [STATE_32DE]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    xor eax, eax
    mov ax, word [STATE_32D4]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32DC]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32DE]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    xor eax, eax
    mov ax, word [STATE_32D4]
    call WRITE_PORT_BYTE
    mov al, bl
    xor edx, edx
    or al, 0x80
    mov dl, al
    xor eax, eax
    mov ax, word [STATE_32DC]
    call WRITE_PORT_BYTE
    mov al, byte [STATE_F5DA8]
    or al, 0x40
    xor edx, edx
    mov dl, al
    xor eax, eax
    xor ecx, ecx
    mov ax, word [STATE_32D4]
    mov cl, bh
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ecx
    mov ax, word [STATE_32DC]
    call WRITE_PORT_BYTE
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    xor eax, eax
    mov ax, word [STATE_32D4]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32DC]
    mov dl, bl
    call WRITE_PORT_BYTE
    mov al, byte [STATE_F5DA8]
    or al, 0x40
    xor edx, edx
    mov dl, al
    xor eax, eax
    mov ax, word [STATE_32D4]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ecx
    mov ax, word [STATE_32DC]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32DE]
    call WRITE_PORT_BYTE
    or byte [STATE_F5DA8], 8
    xor edx, edx
    mov dl, byte [STATE_F5DA8]
    xor eax, eax
    mov ax, word [STATE_32D4]
    call WRITE_PORT_BYTE
    xor eax, eax
    xor edx, edx
    mov ax, word [STATE_32DE]
    call WRITE_PORT_BYTE
    popfw
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
