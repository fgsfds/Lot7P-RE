bits 32

; Floating decimal conversion, sign/exponent processing, and digit generation.
format_float_decimal:
.branch_0:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x24
    mov ebx, dword [ebp + 0x24]
    mov ecx, dword [ebp + 0x28]
    mov esi, dword [ebp + 0x2c]
    mov edi, dword [ebp + 0x34]
    push edi
    xor eax, eax
    push dword [ebp + 0x20]
    mov dword [esi], eax
    push dword [ebp + 0x1c]
    mov dword [ecx], eax
    call FUNCTION_3B3DB
    test eax, eax
    je short .branch_34
    mov ebx, edi
    jmp near .branch_180
.branch_34:
    xor ax, ax
    mov word [ebp - 0x10], ax
    mov word [ebp - 0xe], ax
    mov word [ebp - 0xc], ax
    mov word [ebp - 0xa], ax
    fldz
    fcomp qword [ebp + 0x1c]
    fnstsw ax
    sahf
    je near .branch_138
    jbe short .branch_65
    fld qword [ebp + 0x1c]
    fchs
    mov dword [esi], 0xffffffff
    fstp qword [ebp + 0x1c]
.branch_65:
    push ecx
    push dword [ebp + 0x20]
    push dword [ebp + 0x1c]
    call FUNCTION_3BA73
    mov edx, dword [ecx]
    fstp st0
    test edx, edx
    jge short .branch_7b
    neg edx
.branch_7b:
    lea edx, [nosplit edx + edx*2]
    lea eax, [edx + 5]
    mov dword [ebp - 4], 0xa
    cdq
    idiv dword [ebp - 4]
    mov edx, eax
    cmp dword [ecx], 0
    jge short .branch_95
    neg edx
.branch_95:
    mov dword [ecx], edx
    cmp dword [ebp + 0x30], 0x46
    jne short .branch_9f
    add ebx, edx
.branch_9f:
    test ebx, ebx
    jl short .branch_fc
    cmp ebx, 0x12
    jle short .branch_ad
    mov ebx, 0x12
.branch_ad:
    lea eax, [ebp - 0x10]
    push eax
    push ebx
    push dword [ebp + 0x20]
    push dword [ebp + 0x1c]
    mov eax, dword [ecx]
    call FUNCTION_3B44D
    test eax, eax
    je short .branch_fc
    add dword [ecx], eax
    cmp dword [ebp + 0x30], 0x46
    jne short .branch_e3
    add ebx, eax
    cmp ebx, 1
    jge short .branch_d9
    mov ebx, 1
    jmp short .branch_e3
.branch_d9:
    cmp ebx, 0x12
    jle short .branch_e3
    mov ebx, 0x12
.branch_e3:
    lea eax, [ebp - 0x10]
    push eax
    push ebx
    push dword [ebp + 0x20]
    push dword [ebp + 0x1c]
    mov eax, dword [ecx]
    call FUNCTION_3B44D
    test eax, eax
    jle short .branch_fc
    inc ebx
    inc dword [ecx]
.branch_fc:
    movsx eax, word [ebp - 0xe]
    mov dword [ebp - 8], eax
    movsx eax, word [ebp - 0x10]
    or eax, dword [ebp - 8]
    mov dword [ebp - 8], eax
    movsx eax, word [ebp - 0xc]
    mov dword [ebp - 4], eax
    mov eax, dword [ebp - 8]
    or eax, dword [ebp - 4]
    mov dword [ebp - 4], eax
    movsx eax, word [ebp - 0xa]
    mov dword [ebp - 8], eax
    mov eax, dword [ebp - 4]
    or eax, dword [ebp - 8]
    jne short .branch_138
    mov dword [esi], eax
    mov dword [ecx], eax
    cmp dword [ebp + 0x30], 0x46
    jne short .branch_138
    sub ebx, edx
.branch_138:
    cmp ebx, 1
    jge short .branch_144
    mov ebx, 1
    jmp short .branch_14e
.branch_144:
    cmp ebx, 0x12
    jle short .branch_14e
    mov ebx, 0x12
.branch_14e:
    lea eax, [ebp - 0x10]
    lea edx, [ebp - 0x24]
    call FUNCTION_3B94A
    lea esi, [ebp - 0x24]
    mov ebx, edi
    push es
    mov eax, ds
    mov es, eax
    push edi
.branch_164:
    lodsw
    test al, al
    je short .branch_17d
    stosw
    test ah, ah
    je short .branch_17e
    lodsw
    test al, al
    je short .branch_17d
    stosw
    test ah, ah
    jne short .branch_164
    db 0xa8 ; TEST AL consumes the following STOSB opcode on the linear path
.branch_17d:
    stosb
.branch_17e:
    pop edi
    pop es
.branch_180:
    mov eax, ebx
    leave
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret 0x1c
    push ebp
    push esi
    push edi
    push ecx
    push ebx
    db 0x8b, 0xf2 ; mov esi, edx (load-form encoding)
    db 0x8b, 0xe8 ; mov ebp, eax (load-form encoding)
    mov eax, dword [byte ebp + 0]
    mov edx, dword [ebp + 4]
    db 0x87, 0xf5 ; xchg ebp, esi (load-form encoding)
    mov dword [byte ebp + 0], eax
    mov dword [ebp + 4], edx
    db 0x8b, 0xca ; mov ecx, edx (load-form encoding)
    and ecx, strict dword 0x7ff00000
    je short .branch_1b2
    cmp ecx, strict dword 0x43300000
.branch_1b2:
    jb short .branch_1c4
    db 0x87, 0xee ; xchg esi, ebp (load-form encoding)
.branch_1b6:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov dword [ebp + 4], eax
    mov dword [byte ebp + 0], eax
    pop ebx
    pop ecx
    pop edi
    pop esi
    pop ebp
    ret
.branch_1c4:
    db 0x8b, 0xf9 ; mov edi, ecx (load-form encoding)
    shr ecx, 0x14
    sub cx, 0x3ff
    jb short .branch_1b6
    push edx
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov edx, 0xfff00000
    cmp cl, 0x14
    jbe short .branch_1e9
    sar edx, 0x15
    rcr eax, 1
    sub cl, 0x15
    sar eax, cl
    jmp short .branch_1eb
.branch_1e9:
    sar edx, cl
.branch_1eb:
    and dword [ebp + 4], edx
    and dword [byte ebp + 0], eax
    not edx
    not eax
    db 0x8b, 0xee ; mov ebp, esi (load-form encoding)
    and edx, dword [ebp + 4]
    and eax, dword [byte ebp + 0]
    call FUNCTION_3B7C3
    pop esi
    db 0xb, 0xd2 ; or edx, edx (load-form encoding)
    je short .branch_20f
    and esi, strict dword 0x80000000
    db 0xb, 0xd6 ; or edx, esi (load-form encoding)
.branch_20f:
    mov dword [ebp + 4], edx
    mov dword [byte ebp + 0], eax
    pop ebx
    pop ecx
    pop edi
    pop esi
    pop ebp
    ret
