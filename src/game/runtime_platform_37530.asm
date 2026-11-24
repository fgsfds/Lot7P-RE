bits 32

; Runtime library operation at original retail campaign entry 0x37530; preserve callbacks, ports, register records, and shared returns.
runtime_platform_37530:
    push edx
    mov dl, al
    cmp al, 0x30
    jb short .branch_14
    cmp al, 0x39
    ja short .branch_14
    xor eax, eax
    mov al, dl
    sub eax, 0x30
    jmp short .branch_4e
.branch_14:
    xor eax, eax
    mov al, dl
    call FUNCTION_2DCC0
    mov dl, al
    cmp al, 0x61
    jb short .branch_2c
    cmp al, 0x69
    ja short .branch_2c
    movzx eax, al
    jmp short .branch_3a
.branch_2c:
    cmp dl, 0x6a
    jb short .branch_3f
    cmp dl, 0x72
    ja short .branch_3f
.branch_36:
    xor eax, eax
    mov al, dl
.branch_3a:
    sub eax, 0x57
    jmp short .branch_4e
.branch_3f:
    cmp dl, 0x73
    jb short .branch_49
    cmp dl, 0x7a
    jbe short .branch_36
.branch_49:
    mov eax, 0x25
.branch_4e:
    pop edx
    ret
