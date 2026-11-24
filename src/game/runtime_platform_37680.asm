bits 32

; Runtime library operation at original retail campaign entry 0x37680; preserve callbacks, ports, register records, and shared returns.
runtime_platform_37680:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ebx, eax
    mov ecx, eax
    add ebx, 8
    add ecx, 0xa
    and ebx, strict dword 0xffff
    mov edx, 0xaa
    mov eax, ebx
    call WRITE_PORT_BYTE
    and ecx, strict dword 0xffff
    mov eax, ecx
    call READ_PORT_BYTE
    cmp eax, strict dword 0xaa
    jne short .branch_55
    mov edx, 0x55
    mov eax, ebx
    call WRITE_PORT_BYTE
    mov eax, ecx
    call READ_PORT_BYTE
    cmp eax, 0x55
    jne short .branch_55
    mov eax, 1
    jmp short .branch_57
.branch_55:
    xor eax, eax
.branch_57:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
