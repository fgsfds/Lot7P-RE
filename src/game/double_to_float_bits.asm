bits 32

; Convert EDX:EAX IEEE binary64 bits to binary32 with original range behavior.
double_to_float_bits:
    push ebx
    test edx, 0x7ff00000
    je short .branch_54
    db 0x2b, 0xdb ; sub ebx, ebx (original register encoding)
    db 0x3, 0xc0 ; add eax, eax (original register encoding)
    db 0x13, 0xd2 ; adc edx, edx (original register encoding)
    rcr ebx, 1
    add eax, strict dword 0x20000000
    adc edx, 0
    je near .branch_4b
    cmp edx, strict dword 0x8fe00000
    jae near .branch_4b
    cmp edx, strict dword 0x70200000
    jb near .branch_54
    sub edx, strict dword 0x70000000
    db 0x3, 0xc0 ; add eax, eax (original register encoding)
    db 0x13, 0xd2 ; adc edx, edx (original register encoding)
    db 0x3, 0xc0 ; add eax, eax (original register encoding)
    db 0x13, 0xd2 ; adc edx, edx (original register encoding)
    db 0xb, 0xd3 ; or edx, ebx (original register encoding)
    db 0x8b, 0xc2 ; mov eax, edx (original register encoding)
    pop ebx
    ret
.branch_4b:
    mov eax, 0x7f800000
    db 0xb, 0xc3 ; or eax, ebx (original register encoding)
    pop ebx
    ret
.branch_54:
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    pop ebx
    ret
