bits 32

; Runtime library operation at original retail campaign entry 0x37248; preserve callbacks, ports, register records, and shared returns.
runtime_platform_37248:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    pushfw
    cli
    call VOICE_ENTER_CRITICAL
    mov eax, 1
    mov edx, ebx
    call FUNCTION_35684
    mov ebx, eax
    test eax, eax
    je short .branch_31
    call VOICE_LEAVE_CRITICAL
    popfw
    mov eax, ebx
    jmp near .branch_bb
.branch_31:
    mov edx, 0x46
    mov ax, word [STATE_32E6]
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, ecx
    mov ax, word [STATE_32EA]
    call WRITE_PORT_BYTE
    or byte [STATE_F5DBC], 4
    xor eax, eax
    mov edx, 0x45
    mov ax, word [STATE_32E6]
    call WRITE_PORT_BYTE
    xor edx, edx
    xor eax, eax
    mov dl, byte [STATE_F5DBC]
    mov ax, word [STATE_32EA]
    call WRITE_PORT_BYTE
    mov dl, byte [STATE_F5FAC]
    xor eax, eax
    or dl, 1
    mov ax, word [STATE_32D8]
    mov byte [STATE_F5FAC], dl
    mov edx, 4
    call WRITE_PORT_BYTE
    xor eax, eax
    mov edx, dword [STATE_F5FAC]
    mov ax, word [STATE_32DA]
    call WRITE_PORT_BYTE
    call VOICE_LEAVE_CRITICAL
    popfw
    xor eax, eax
.branch_bb:
    lea esp, [ebp - 8]
    pop ecx
    pop ebx
    pop ebp
    ret
    db 0x8b, 0xc0 ; mov eax, eax (original register encoding)
