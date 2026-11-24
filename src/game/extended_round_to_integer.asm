bits 32

; Round an 80-bit value in place using the requested x87 rounding-control mode.
extended_round_to_integer:
.branch_0:
    push edi
    db 0x8b, 0xf8 ; mov edi, eax (load-form encoding)
    db 0x2b, 0xdb ; sub ebx, ebx (load-form encoding)
    mov bx, word [edi + 8]
    cmp dx, 0x400
    je short .branch_15
    cmp dx, 0x800
.branch_15:
    jne short .branch_20
    db 0xa, 0xff ; or bh, bh (load-form encoding)
    jns short .branch_20
    xor dx, 0xc00
.branch_20:
    cmp dx, 0xc00
    jne short .branch_2b
    mov dx, 0x400
.branch_2b:
    and bx, 0x7fff
    sub bx, 0x403f
    jl short .branch_39
    pop edi
    ret
.branch_39:
    mov ecx, dword [edi]
    add bx, 0x20
    jl short .branch_8f
    mov eax, dword cs:[ebx*4 + MANTISSA_MASKS]
    db 0x23, 0xc8 ; and ecx, eax (load-form encoding)
    xor dword [edi], ecx
    inc eax
    cmp dx, 0x400
    je short .branch_8d
    cmp dx, 0
    jne short .branch_7a
    db 0x3, 0xc9 ; add ecx, ecx (load-form encoding)
    db 0x3b, 0xc1 ; cmp eax, ecx (load-form encoding)
    ja near .branch_8d
    jne short .branch_7a
    rol eax, 1
    jae short .branch_70
    test dword [edi + 4], eax
    jmp short .branch_72
.branch_70:
    test dword [edi], eax
.branch_72:
    je near .branch_8d
    ror eax, 1
.branch_7a:
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je short .branch_8d
    add dword [edi], eax
    adc dword [edi + 4], 0
    jae short .branch_8d
    rcr dword [edi + 4], 1
    inc word [edi + 8]
.branch_8d:
    pop edi
    ret
.branch_8f:
    push esi
    mov dword [edi], 0
    mov esi, dword [edi + 4]
    add bx, 0x20
    jl short .branch_f2
    mov eax, dword cs:[ebx*4 + MANTISSA_MASKS]
    db 0x23, 0xf0 ; and esi, eax (load-form encoding)
    xor dword [edi + 4], esi
    inc eax
    cmp dx, 0x400
    je short .branch_ef
    cmp dx, 0
    jne short .branch_df
    rol ecx, 1
    db 0x13, 0xf6 ; adc esi, esi (load-form encoding)
    db 0x3b, 0xc6 ; cmp eax, esi (load-form encoding)
    ja near .branch_ef
    jne short .branch_df
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    jne near .branch_e3
    db 0x3, 0xc0 ; add eax, eax (load-form encoding)
    jb short .branch_d7
    test dword [edi + 4], eax
.branch_d7:
    je near .branch_ef
    shr eax, 1
.branch_df:
    db 0xb, 0xce ; or ecx, esi (load-form encoding)
    je short .branch_ef
.branch_e3:
    add dword [edi + 4], eax
    jae short .branch_ef
    rcr dword [edi + 4], 1
    inc word [edi + 8]
.branch_ef:
    pop esi
    pop edi
    ret
.branch_f2:
    cmp dx, 0x400
    je short .branch_127
    cmp dx, 0
    jne short .branch_117
    inc bx
    jne near .branch_127
    cmp esi, strict dword 0x80000000
    jne short .branch_117
    db 0xb, 0xc9 ; or ecx, ecx (load-form encoding)
    je near .branch_127
.branch_117:
    mov dword [edi + 4], 0x80000000
    or word [edi + 8], 0x3fff
    pop esi
    pop edi
    ret
.branch_127:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov dword [edi + 4], eax
    mov word [edi + 8], ax
    pop esi
    pop edi
    ret
