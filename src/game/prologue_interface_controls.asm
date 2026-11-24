bits 32

; Additional prologue interface and control routines.
prologue_interface_controls:
%if EDITION == 0
%elif EDITION == 1
.branch_0:
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 0x54
    mov ebx, eax
    mov ecx, 0x14
    mov edi, esp
    mov esi, CODE_10_W2
    rep movsd
    movsb
    cmp ax, strict word 4
    jb short .branch_52
    jbe short .branch_7b
    cmp ax, strict word 7
    jb short .branch_47
    jbe near .branch_89
    cmp ax, strict word 0xa
    jb near .branch_db
    jbe short .branch_90
    cmp ax, strict word 0x63
    je near .branch_b0
    jmp near .branch_db
.branch_47:
    cmp ax, strict word 6
    je short .branch_82
    jmp near .branch_db
.branch_52:
    cmp ax, strict word 1
    jb near .branch_db
    jbe short .branch_66
    cmp ax, strict word 2
    jbe short .branch_6d
    jmp short .branch_74
.branch_66:
    push strict dword STATE_2F9_W2
    jmp short .branch_ce
.branch_6d:
    push strict dword STATE_330_W2
    jmp short .branch_ce
.branch_74:
    push strict dword STATE_366_W2
    jmp short .branch_ce
.branch_7b:
    push strict dword STATE_39D_W2
    jmp short .branch_ce
.branch_82:
    push strict dword STATE_3D2_W2
    jmp short .branch_ce
.branch_89:
    push strict dword STATE_41F_W2
    jmp short .branch_ce
.branch_90:
    mov eax, edx
    call FUNCTION_1D574
    shr eax, 1
    mov ecx, 0x28
    sub ecx, eax
    mov eax, ecx
    mov ecx, esp
    add eax, ecx
    call FUNCTION_1D53C
    mov eax, esp
    push eax
    jmp short .branch_ce
.branch_b0:
    mov eax, edx
    call FUNCTION_1D574
    shr eax, 1
    mov ecx, 0x28
    sub ecx, eax
    mov eax, ecx
    mov ecx, esp
    add eax, ecx
    call FUNCTION_1D53C
    mov eax, esp
    push eax
.branch_ce:
    push strict dword STATE_6FE4_W2
    call FUNCTION_1D21B
    add esp, 8
.branch_db:
    mov eax, 3
    int 0x10
    push strict dword STATE_460_W2
    call FUNCTION_1BCBE
    add esp, 4
    push strict dword STATE_4B1_W2
    call FUNCTION_1BCBE
    add esp, 4
    push strict dword STATE_6FE4_W2
    push strict dword STATE_503_W2
    call FUNCTION_1BCBE
    add esp, 8
    push strict dword STATE_507_W2
    call FUNCTION_1BCBE
    add esp, 4
    push strict dword STATE_559_W2
    call FUNCTION_1BCBE
    add esp, 4
    cmp bx, 0x63
    je short .branch_16d
    cmp word [STATE_16D5_W2], 0
    je short .branch_155
    mov eax, 0x3e8
    call FUNCTION_770B
    xor eax, eax
    xor edx, edx
    call FUNCTION_83CB
    call FUNCTION_52A
    call FUNCTION_E0BC
.branch_155:
    cmp dword [STATE_1624_W2], 0
    je short .branch_163
    call FUNCTION_1AEE7
.branch_163:
    mov eax, 0x63
    jmp near FUNCTION_1BCE3
.branch_16d:
    cmp byte [STATE_9B395_W4], 0
    jne short .branch_1a3
    cmp byte [STATE_9B3B0_W4], 0
    jne short .branch_1a3
    cmp byte [STATE_9B430_W4], 0
    jne short .branch_1a3
    cmp byte [STATE_9B3CD_W4], 0
    jne short .branch_1a3
    cmp byte [STATE_9B3CC_W4], 0
    jne short .branch_1a3
    cmp byte [STATE_9B3B1_W4], 0
    je short .branch_16d
.branch_1a3:
    add esp, 0x54
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x18
    mov dword [STATE_EBB98_W4], 0x11
    mov dword [STATE_EBB88_W4], 0
    push strict dword STATE_8DC4_W2
    push strict dword STATE_8DA0_W2
    xor eax, eax
    mov edx, STATE_4F9C_W2
    mov ebx, STATE_4FAC_W2
    mov ecx, STATE_4FBC_W2
    call FUNCTION_1CEF
    cmp eax, -1
    jne short .branch_1fc
    mov eax, 1
    mov edx, STATE_BC_W2
    call .branch_0
.branch_1fc:
    cmp byte [STATE_16DC_W2], 1
    je short .branch_23f
    mov dword [STATE_4F9C_W2], 0xdc0d
    mov dword [STATE_4FAC_W2], 0xffff85bc
    mov dword [STATE_4FBC_W2], 0
    mov word [STATE_8DA0_W2], 0x200
    mov word [STATE_8DC4_W2], 0xa4
    mov dword [STATE_C4950_W4], 0
.branch_23f:
    call FUNCTION_18E66
    mov word [STATE_1631_W2], 0x11
    mov dword [esp + 0x10], 0
.branch_255:
    mov edx, dword [esp + 0x10]
    mov eax, dword [STATE_4F9C_W2]
    mov dword [edx*4 + STATE_4F9C_W2], eax
    mov eax, dword [STATE_4FAC_W2]
    mov dword [edx*4 + STATE_4FAC_W2], eax
    mov eax, dword [STATE_4FBC_W2]
    mov dword [edx*4 + STATE_4FBC_W2], eax
    mov eax, edx
    mov bx, word [STATE_8DA0_W2]
    mov word [nosplit edx*2 + STATE_8DA0_W2], bx
    mov bx, word [STATE_8DC4_W2]
    mov word [nosplit edx*2 + STATE_8DC4_W2], bx
    mov word [nosplit edx*2 + STATE_8DC0_W2], bx
    mov dword [edx*4 + STATE_4FDC_W2], 0x64
    mov dword [edx*4 + STATE_4FD4_W2], 0
    mov byte [edx + STATE_911A_W2], 3
    mov word [nosplit edx*2 + STATE_8DAC_W2], 0xffff
    mov dword [edx*4 + STATE_4FCC_W2], 0x300
    mov word [nosplit edx*2 + STATE_8DA8_W2], 0
    mov word [nosplit edx*2 + STATE_8DB0_W2], 0xffff
    mov byte [edx + STATE_9120_W2], 0
    mov byte [edx + STATE_911E_W2], 0
    mov byte [edx + STATE_911C_W2], 0
    mov word [nosplit edx*2 + STATE_8DA4_W2], 0x140
    mov word [nosplit edx*2 + STATE_8E98_W2], 0
    mov dword [edx*4 + STATE_70CC_W2], 0x64
    mov dx, word [STATE_1631_W2]
    mov word [nosplit eax*2 + STATE_8E88_W2], dx
    mov word [nosplit eax*2 + STATE_8E74_W2], 0xa0
    mov word [nosplit eax*2 + STATE_8E78_W2], 0xa0
    mov word [nosplit eax*2 + STATE_8E68_W2], dx
    mov word [nosplit eax*2 + STATE_8E64_W2], 6
    mov word [nosplit eax*2 + STATE_8E60_W2], 0xd
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 2
    jl near .branch_255
    call FUNCTION_6979
    mov dword [esp + 0x10], 0
.branch_37a:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_913A_W2], 0
    mov byte [eax + STATE_9134_W2], 0
    mov byte [eax + STATE_912E_W2], 0
    mov word [nosplit eax*2 + STATE_90F8_W2], 0
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 3
    jl short .branch_37a
    mov dword [esp + 0x10], 0
.branch_3b0:
    mov eax, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_8D90_W2], 0
    mov word [nosplit eax*2 + STATE_8D74_W2], 0xffff
    mov word [nosplit eax*2 + STATE_8D54_W2], 0
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 2
    jl short .branch_3b0
    mov word [STATE_9112_W2], 0
    mov word [STATE_9110_W2], 0
    mov word [STATE_910C_W2], 0
    mov word [STATE_910A_W2], 0
    mov word [STATE_9108_W2], 0
    mov word [STATE_9106_W2], 0
    mov word [STATE_9104_W2], 0
    mov dword [esp + 0x10], 0
    jmp near .branch_d95
.branch_429:
    mov ebx, dword [esp + 0x10]
    shl ebx, 5
    mov edi, dword [ebx + STATE_C34B0_W4]
    and edi, strict dword 0xffff
    cmp edi, 0xc
    jb short .branch_469
    jbe near .branch_4f3
    cmp edi, 0xe
    jb near .branch_7a7
    jbe near .branch_973
    cmp edi, 0xf
    jbe near .branch_a55
    cmp edi, 0x50
    je short .branch_47c
    jmp near .branch_d91
.branch_469:
    cmp edi, 0xa
    jb short .branch_472
    jbe short .branch_4ad
    jmp short .branch_4d0
.branch_472:
    cmp edi, 4
    je short .branch_48a
    jmp near .branch_d91
.branch_47c:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D58_W2], eax
    jmp near .branch_d91
.branch_48a:
    mov dx, word [STATE_910C_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_4C04_W2], bx
    inc edx
    mov word [STATE_910C_W2], dx
    jmp near .branch_d91
.branch_4ad:
    mov dx, word [STATE_9112_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_4C64_W2], bx
    inc edx
    mov word [STATE_9112_W2], dx
    jmp near .branch_d91
.branch_4d0:
    mov dx, word [STATE_9110_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_4C44_W2], bx
    inc edx
    mov word [STATE_9110_W2], dx
    jmp near .branch_d91
.branch_4f3:
    mov dword [esp + 8], 0x7fffffff
    mov dword [esp + 0xc], 0x7fffffff
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov di, word [ebx + STATE_C3494_W4]
    mov ax, word [ebx + STATE_C3496_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp short .branch_58f
.branch_52c:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_541
    mov dword [esp + 8], edx
.branch_541:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp + 0xc]
    jge short .branch_556
    mov dword [esp + 0xc], edx
.branch_556:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_56b
    mov dword [esp + 4], edx
.branch_56b:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp]
    jle short .branch_57e
    mov dword [esp], edx
.branch_57e:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CB4B0_W4], 3
    jne short .branch_58e
    mov esi, ebx
.branch_58e:
    inc ebx
.branch_58f:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_52c
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CB494_W4]
    cmp eax, dword [esp + 8]
    jne short .branch_5ba
    movsx eax, word [STATE_910A_W2]
    mov word [nosplit eax*2 + STATE_4BE4_W2], 0xfff0
.branch_5ba:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CB498_W4]
    cmp eax, dword [esp + 0xc]
    jne short .branch_5dc
    movsx eax, word [STATE_910A_W2]
    mov word [nosplit eax*2 + STATE_4BD4_W2], 0xfff0
.branch_5dc:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CB494_W4]
    cmp eax, dword [esp + 4]
    jne short .branch_5fe
    movsx eax, word [STATE_910A_W2]
    mov word [nosplit eax*2 + STATE_4BE4_W2], 0x10
.branch_5fe:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CB498_W4]
    cmp eax, dword [esp]
    jne short .branch_61f
    movsx eax, word [STATE_910A_W2]
    mov word [nosplit eax*2 + STATE_4BD4_W2], 0x10
.branch_61f:
    movsx eax, di
    shl eax, 5
    mov dx, word [eax + STATE_CB4A8_W4]
    movsx eax, word [STATE_910A_W2]
    mov dword [eax*4 + STATE_4C74_W2], 0x7fffffff
    mov dword [eax*4 + STATE_4CB4_W2], 0x7fffffff
    mov dword [eax*4 + STATE_4C94_W2], 0x80000000
    mov dword [eax*4 + STATE_4CD4_W2], 0x80000000
    movsx eax, dx
    shl eax, 5
    mov di, word [eax + STATE_C3494_W4]
    mov ax, word [eax + STATE_C3496_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp near .branch_70f
.branch_682:
    movsx edx, word [STATE_910A_W2]
    shl edx, 2
    mov eax, ebx
    shl eax, 5
    mov ecx, dword [eax + STATE_CB494_W4]
    cmp ecx, dword [edx + STATE_4C74_W2]
    jge short .branch_6a5
    mov dword [edx + STATE_4C74_W2], ecx
.branch_6a5:
    mov edx, ebx
    shl edx, 5
    movsx eax, word [STATE_910A_W2]
    shl eax, 2
    mov ecx, dword [edx + STATE_CB498_W4]
    cmp ecx, dword [eax + STATE_4CB4_W2]
    jge short .branch_6c8
    mov dword [eax + STATE_4CB4_W2], ecx
.branch_6c8:
    movsx edx, word [STATE_910A_W2]
    shl edx, 2
    mov eax, ebx
    shl eax, 5
    mov ecx, dword [eax + STATE_CB494_W4]
    cmp ecx, dword [edx + STATE_4C94_W2]
    jle short .branch_6eb
    mov dword [edx + STATE_4C94_W2], ecx
.branch_6eb:
    mov eax, ebx
    shl eax, 5
    movsx edx, word [STATE_910A_W2]
    shl edx, 2
    mov ecx, dword [eax + STATE_CB498_W4]
    cmp ecx, dword [edx + STATE_4CD4_W2]
    jle short .branch_70e
    mov dword [edx + STATE_4CD4_W2], ecx
.branch_70e:
    inc ebx
.branch_70f:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_682
    movsx eax, word [STATE_910A_W2]
    mov ebx, dword [esp + 0x10]
    shl ebx, 5
    movzx edx, word [ebx + STATE_C3494_W4]
    shl edx, 5
    mov ecx, dword [edx + STATE_CB494_W4]
    sub ecx, dword [esp + 8]
    add dword [eax*4 + STATE_4C74_W2], ecx
    mov ecx, dword [edx + STATE_CB498_W4]
    sub ecx, dword [esp + 0xc]
    add dword [eax*4 + STATE_4CB4_W2], ecx
    mov ecx, dword [esp + 4]
    sub ecx, dword [edx + STATE_CB494_W4]
    sub dword [eax*4 + STATE_4C94_W2], ecx
    mov ecx, dword [esp]
    sub ecx, dword [edx + STATE_CB498_W4]
    sub dword [eax*4 + STATE_4CD4_W2], ecx
    mov edx, dword [ebx + STATE_C34A8_W4]
    mov dword [eax*4 + STATE_38A4_W2], edx
    mov dx, word [STATE_910A_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_4BF4_W2], bx
    inc edx
    mov word [STATE_910A_W2], dx
    jmp near .branch_d91
.branch_7a7:
    mov di, word [ebx + STATE_C3494_W4]
    mov ax, word [ebx + STATE_C3496_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp near .branch_961
.branch_7c4:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CB4B0_W4], 4
    jne near .branch_960
    movsx ecx, word [eax + STATE_CB49C_W4]
    shl ecx, 5
    movsx edi, word [ecx + STATE_CB49C_W4]
    shl edi, 5
    movsx esi, word [edi + STATE_CB49C_W4]
    shl esi, 5
    movsx esi, word [esi + STATE_CB49C_W4]
    shl esi, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esi + STATE_CB494_W4]
    jne short .branch_877
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esi + STATE_CB498_W4]
    jne short .branch_877
    movsx ebp, word [STATE_9108_W2]
    mov edx, ebp
    shl edx, 4
    mov word [edx + STATE_41D4_W2], bx
    mov ax, word [eax + STATE_CB49C_W4]
    mov word [edx + STATE_41D6_W2], ax
    mov ax, word [ecx + STATE_CB49C_W4]
    mov word [edx + STATE_41D8_W2], ax
    mov ax, word [edi + STATE_CB49C_W4]
    mov word [edx + STATE_41DA_W2], ax
    mov word [nosplit ebp*2 + STATE_3914_W2], 0x600
    mov word [nosplit ebp*2 + STATE_3A94_W2], 0
    mov word [nosplit ebp*2 + STATE_3994_W2], 0xffff
    jmp short .branch_8f0
.branch_877:
    mov edx, ebx
    shl edx, 5
    movsx eax, word [STATE_9108_W2]
    shl eax, 4
    mov dx, word [edx + STATE_CB49C_W4]
    mov word [eax + STATE_41D4_W2], dx
    mov word [eax + STATE_41D6_W2], bx
    mov eax, ebx
    call FUNCTION_13FEB
    mov edx, eax
    movsx eax, word [STATE_9108_W2]
    shl eax, 4
    mov word [eax + STATE_41D8_W2], dx
    movsx eax, dx
    call FUNCTION_13FEB
    mov edx, eax
    movsx ecx, word [STATE_9108_W2]
    mov eax, ecx
    shl eax, 4
    mov word [eax + STATE_41DA_W2], dx
    mov word [nosplit ecx*2 + STATE_3914_W2], 0x200
    mov word [nosplit ecx*2 + STATE_3A94_W2], 0
    mov word [nosplit ecx*2 + STATE_3994_W2], 1
.branch_8f0:
    xor esi, esi
    movsx ecx, word [STATE_9108_W2]
.branch_8f9:
    mov edx, ecx
    shl edx, 4
    mov eax, esi
    movsx edx, word [nosplit edx + eax*2 + STATE_41D4_W2]
    shl edx, 5
    mov edi, ecx
    shl edi, 5
    shl eax, 2
    add eax, edi
    mov edi, dword [edx + STATE_CB494_W4]
    mov dword [eax + STATE_43D4_W2], edi
    mov edx, dword [edx + STATE_CB498_W4]
    mov dword [eax + STATE_47D4_W2], edx
    inc esi
    cmp esi, 4
    jl short .branch_8f9
    mov eax, dword [esp + 0x10]
    mov word [nosplit ecx*2 + STATE_4194_W2], ax
    mov ax, word [nosplit ecx*2 + STATE_3A94_W2]
    mov word [nosplit ecx*2 + STATE_38C4_W2], ax
    mov word [nosplit ecx*2 + STATE_3954_W2], 0
    inc word [STATE_9108_W2]
.branch_960:
    inc ebx
.branch_961:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_7c4
    jmp near .branch_d91
.branch_973:
    mov di, word [ebx + STATE_C3494_W4]
    mov ax, word [ebx + STATE_C3496_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    mov dword [esp + 8], 0
    mov dword [esp + 0xc], 0
    movsx ebx, di
    jmp short .branch_9b7
.branch_99d:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    add dword [esp + 8], edx
    mov eax, dword [eax + STATE_CB498_W4]
    add dword [esp + 0xc], eax
    inc ebx
.branch_9b7:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_99d
    movsx edx, di
    sub eax, edx
    lea ecx, [eax + 1]
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    movsx ebx, word [STATE_9106_W2]
    mov dword [ebx*4 + STATE_3904_W2], eax
    mov eax, dword [esp + 0xc]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [ebx*4 + STATE_390C_W2], eax
    xor esi, esi
    movsx ecx, word [STATE_9106_W2]
.branch_9fc:
    movsx edx, di
    add edx, esi
    shl edx, 5
    mov eax, ecx
    shl eax, 2
    sub eax, ecx
    shl eax, 4
    mov ebx, esi
    shl ebx, 2
    add eax, ebx
    mov ebx, dword [edx + STATE_CB494_W4]
    mov dword [eax + STATE_39D4_W2], ebx
    mov edx, dword [edx + STATE_CB498_W4]
    mov dword [eax + STATE_3A34_W2], edx
    inc esi
    cmp esi, 0xc
    jl short .branch_9fc
    mov eax, dword [esp + 0x10]
    mov word [nosplit ecx*2 + STATE_8D7C_W2], ax
    mov word [nosplit ecx*2 + STATE_8D78_W2], 0
    inc word [STATE_9106_W2]
    jmp near .branch_d91
.branch_a55:
    movsx edx, word [STATE_9104_W2]
    mov eax, edx
    shl eax, 8
    mov ecx, dword [esp + 0x10]
    mov word [eax + STATE_3B94_W2], cx
    mov dword [edx*4 + STATE_385C_W2], 0
    mov dword [esp + 8], 0x7fffffff
    mov dword [esp + 0xc], 0x7fffffff
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov di, word [ebx + STATE_C3494_W4]
    mov ax, word [ebx + STATE_C3496_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp short .branch_b03
.branch_ab0:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_ac5
    mov dword [esp + 8], edx
.branch_ac5:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp + 0xc]
    jge short .branch_ada
    mov dword [esp + 0xc], edx
.branch_ada:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_aef
    mov dword [esp + 4], edx
.branch_aef:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp]
    jle short .branch_b02
    mov dword [esp], edx
.branch_b02:
    inc ebx
.branch_b03:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_ab0
    movsx ebx, di
    jmp near .branch_b98
.branch_b14:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CB4B0_W4], 5
    jne near .branch_b97
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 8]
    jle short .branch_b6b
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp + 0xc]
    jle short .branch_b6b
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 4]
    jge short .branch_b6b
    mov edx, dword [eax + STATE_CB498_W4]
    cmp edx, dword [esp]
    jge short .branch_b6b
    movsx edx, word [STATE_9104_W2]
    mov eax, dword [eax + STATE_CB494_W4]
    mov dword [edx*4 + STATE_388C_W2], eax
    jmp short .branch_b97
.branch_b6b:
    mov edx, ebx
    shl edx, 5
    movsx ecx, word [STATE_9104_W2]
    mov eax, ecx
    mov edi, dword [ecx*4 + STATE_385C_W2]
    shl ecx, 5
    mov edx, dword [edx + STATE_CB494_W4]
    mov dword [ecx + edi*4 + STATE_3AD4_W2], edx
    inc dword [eax*4 + STATE_385C_W2]
.branch_b97:
    inc ebx
.branch_b98:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_b14
    mov ebx, 1
    jmp short .branch_bee
.branch_bac:
    xor esi, esi
    jmp short .branch_be9
.branch_bb0:
    movsx eax, word [STATE_9104_W2]
    shl eax, 5
    mov edx, ebx
    shl edx, 2
    add edx, eax
    mov ecx, esi
    shl ecx, 2
    add eax, ecx
    mov ecx, dword [edx + STATE_3AD4_W2]
    cmp ecx, dword [eax + STATE_3AD4_W2]
    jge short .branch_be8
    mov edi, dword [eax + STATE_3AD4_W2]
    mov dword [edx + STATE_3AD4_W2], edi
    mov dword [eax + STATE_3AD4_W2], ecx
.branch_be8:
    inc esi
.branch_be9:
    cmp esi, ebx
    jl short .branch_bb0
    inc ebx
.branch_bee:
    movsx eax, word [STATE_9104_W2]
    shl eax, 2
    cmp ebx, dword [eax + STATE_385C_W2]
    jl short .branch_bac
    mov dword [eax + STATE_3874_W2], 0
    xor ebx, ebx
    jmp short .branch_c4c
.branch_c0e:
    mov ecx, eax
    shl ecx, 5
    mov eax, ebx
    mov eax, dword [ecx + eax*4 + STATE_3AD4_W2]
    sub eax, dword [edx + STATE_388C_W2]
    call FUNCTION_1D852
    mov edi, eax
    mov eax, dword [edx + STATE_3874_W2]
    mov eax, dword [ecx + eax*4 + STATE_3AD4_W2]
    sub eax, dword [edx + STATE_388C_W2]
    call FUNCTION_1D852
    cmp edi, eax
    jge short .branch_c4b
    mov dword [edx + STATE_3874_W2], ebx
.branch_c4b:
    inc ebx
.branch_c4c:
    movsx eax, word [STATE_9104_W2]
    mov edx, eax
    shl edx, 2
    cmp ebx, dword [edx + STATE_385C_W2]
    jl short .branch_c0e
    mov ebx, dword [esp + 8]
    mov dword [edx + STATE_37E4_W2], ebx
    mov ebx, dword [esp + 0xc]
    mov dword [edx + STATE_3814_W2], ebx
    mov ebx, dword [esp + 4]
    mov dword [edx + STATE_37FC_W2], ebx
    mov ebx, dword [esp]
    mov dword [edx + STATE_382C_W2], ebx
    mov word [nosplit eax*2 + STATE_8D80_W2], 1
    xor ebx, ebx
    jmp near .branch_d5e
.branch_c98:
    cmp ebx, dword [esp + 0x10]
    je near .branch_d5d
    mov ecx, ebx
    shl ecx, 5
    mov di, word [ecx + STATE_C3494_W4]
    movsx edx, di
    shl edx, 5
    movsx eax, word [STATE_9104_W2]
    shl eax, 2
    mov edi, dword [edx + STATE_CB494_W4]
    cmp edi, dword [eax + STATE_37E4_W2]
    jle near .branch_d5d
    mov edi, dword [edx + STATE_CB498_W4]
    cmp edi, dword [eax + STATE_3814_W2]
    jle near .branch_d5d
    mov edi, dword [edx + STATE_CB494_W4]
    cmp edi, dword [eax + STATE_37FC_W2]
    jge short .branch_d5d
    mov edx, dword [edx + STATE_CB498_W4]
    cmp edx, dword [eax + STATE_382C_W2]
    jge short .branch_d5d
    cmp dword [ecx + STATE_C34B0_W4], 0x10
    jne short .branch_d11
    mov dword [ecx + STATE_C34B0_W4], 0x11
.branch_d11:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [esp + 0x10]
    shl edx, 5
    mov ecx, dword [eax + STATE_C34A8_W4]
    cmp ecx, dword [edx + STATE_C34A8_W4]
    je short .branch_d39
    or byte [eax + STATE_C3498_W4], 0x40
    or byte [eax + STATE_C34A4_W4], 0x40
.branch_d39:
    movsx edx, word [STATE_9104_W2]
    mov eax, edx
    movsx ecx, word [nosplit edx*2 + STATE_8D80_W2]
    shl edx, 8
    mov word [nosplit edx + ecx*2 + STATE_3B94_W2], bx
    inc word [nosplit eax*2 + STATE_8D80_W2]
.branch_d5d:
    inc ebx
.branch_d5e:
    movsx eax, word [STATE_ECC5E_W4]
    cmp ebx, eax
    jl near .branch_c98
    movsx eax, word [STATE_9104_W2]
    mov dword [eax*4 + STATE_3844_W2], 0x40
    mov dword [eax*4 + STATE_37CC_W2], 0x960
    inc word [STATE_9104_W2]
.branch_d91:
    inc dword [esp + 0x10]
.branch_d95:
    movsx eax, word [STATE_ECC5E_W4]
    cmp eax, dword [esp + 0x10]
    jg near .branch_429
    mov word [STATE_910E_W2], 0
    mov dword [esp + 0x10], 0
    jmp near .branch_e6e
.branch_dbc:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    mov eax, dword [eax + STATE_CB4B0_W4]
    cmp eax, 0x79
    jb short .branch_df7
    jbe near .branch_e40
    cmp eax, 0x7c
    jb short .branch_ded
    jbe near .branch_e56
    cmp eax, 0x7d
    je near .branch_e61
    jmp near .branch_e6a
.branch_ded:
    cmp eax, 0x7b
    je short .branch_e4b
    jmp near .branch_e6a
.branch_df7:
    cmp eax, 0x66
    jb short .branch_e05
    jbe short .branch_e2a
    cmp eax, 0x67
    je short .branch_e35
    jmp short .branch_e6a
.branch_e05:
    cmp eax, 1
    jne short .branch_e6a
    mov dx, word [STATE_910E_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_4C24_W2], bx
    inc edx
    mov word [STATE_910E_W2], dx
    jmp short .branch_e6a
.branch_e2a:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D68_W2], eax
    jmp short .branch_e6a
.branch_e35:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D64_W2], eax
    jmp short .branch_e6a
.branch_e40:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D6C_W2], eax
    jmp short .branch_e6a
.branch_e4b:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D70_W2], eax
    jmp short .branch_e6a
.branch_e56:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D50_W2], eax
    jmp short .branch_e6a
.branch_e61:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D5C_W2], eax
.branch_e6a:
    inc dword [esp + 0x10]
.branch_e6e:
    movsx eax, word [STATE_ECC5C_W4]
    cmp eax, dword [esp + 0x10]
    jg near .branch_dbc
    mov dword [esp + 0x10], 0
.branch_e87:
    mov eax, dword [esp + 0x10]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    shl ebx, 3
    cmp word [ebx + STATE_9B4B2_W4], 0x20
    jge near .branch_102a
    mov ax, word [ebx + STATE_9B4A4_W4]
    cmp ax, strict word 0x600
    jb short .branch_ee4
    jbe short .branch_f0e
    cmp ax, strict word 0x700
    jb short .branch_ed9
    jbe short .branch_f2b
    cmp ax, strict word 0x800
    jb near .branch_fca
    jbe near .branch_f54
    cmp ax, strict word 0x900
    je near .branch_f6e
    jmp near .branch_fca
.branch_ed9:
    cmp ax, strict word 0x640
    je short .branch_f2b
    jmp near .branch_fca
.branch_ee4:
    cmp ax, strict word 0x33
    jb short .branch_eff
    jbe near .branch_fc1
    cmp ax, strict word 0x582
    je near .branch_fa7
    jmp near .branch_fca
.branch_eff:
    cmp ax, strict word 0x32
    je near .branch_f88
    jmp near .branch_fca
.branch_f0e:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D3B
    mov dword [ebx + STATE_9B4B4_W4], 0x18
    jmp near .branch_fca
.branch_f2b:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D3B
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9B4B4_W4], 0x30
    jmp near .branch_fca
.branch_f54:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D3B
    mov dword [ebx + STATE_9B4B4_W4], 0x48
    jmp short .branch_fca
.branch_f6e:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D3B
    mov dword [ebx + STATE_9B4B4_W4], 0xf0
    jmp short .branch_fca
.branch_f88:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D48_W2], eax
    mov edx, 2
    call FUNCTION_12D3B
    mov dword [ebx + STATE_9B4B4_W4], 0x64
    jmp short .branch_fca
.branch_fa7:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D3B
    mov dword [ebx + STATE_9B4B4_W4], 0x270f
    jmp short .branch_fca
.branch_fc1:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_8D48_W2], eax
.branch_fca:
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9B4A4_W4]
    cmp ax, strict word 0x640
    jb short .branch_1003
    jbe short .branch_1017
    cmp ax, strict word 0x700
    jb short .branch_ffd
    jbe short .branch_1017
    cmp ax, strict word 0x800
    jb short .branch_102a
    jbe short .branch_1017
    cmp ax, strict word 0x900
.branch_ff9:
    je short .branch_1017
    jmp short .branch_102a
.branch_ffd:
    cmp ax, strict word 0x6a4
    jmp short .branch_ff9
.branch_1003:
    cmp ax, strict word 0x582
    jb short .branch_1011
    jbe short .branch_1017
    cmp ax, strict word 0x600
    jmp short .branch_ff9
.branch_1011:
    cmp ax, strict word 0x32
    jne short .branch_102a
.branch_1017:
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    or byte [eax*8 + STATE_9B4A0_W4], 1
.branch_102a:
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x400
    jl near .branch_e87
    mov dword [esp + 0x10], 0
.branch_1044:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_82F74_W4], 0xff
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x80
    jl short .branch_1044
    mov dword [esp + 0x10], 0
.branch_1065:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_82D74_W4], 0xff
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x80
    jl short .branch_1065
    mov eax, dword [STATE_8EA0_W2]
    mov dword [STATE_8D9C_W2], eax
    movsx edx, word [STATE_17A8_W2]
    movsx edx, word [nosplit edx*2 + STATE_8DA4_W2]
    mov eax, edx
    sar eax, 1
    mov ebx, 0xa0
    sub ebx, eax
    mov dword [esp + 8], ebx
    lea eax, [ebx + edx - 1]
    mov dword [esp + 4], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 0xc], ebx
    add eax, ebx
    dec eax
    mov dword [esp], eax
    mov eax, dword [esp + 8]
    mov edx, ebx
    mov ebx, dword [esp + 4]
    mov ecx, dword [esp]
    call FUNCTION_18D73
    add esp, 0x18
    jmp near FUNCTION_657B
%elif EDITION == 2
%elif EDITION == 3
.branch_0:
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x54
    push eax
    mov ecx, 0x14
    lea edi, [esp + 4]
    mov esi, CODE_10_W2
    rep movsd
    movsb
    xor ebx, ebx
    cmp ax, strict word 4
    jb short .branch_57
    jbe short .branch_83
    cmp ax, strict word 7
    jb short .branch_4f
    jbe near .branch_98
    cmp ax, strict word 0xa
    jb near .branch_f2
    jbe near .branch_9f
    cmp ax, strict word 0x63
    je near .branch_c3
    jmp near .branch_f2
.branch_4f:
    cmp ax, strict word 5
    jbe short .branch_8a
    jmp short .branch_91
.branch_57:
    cmp ax, strict word 1
    jb near .branch_f2
    jbe short .branch_6b
    cmp ax, strict word 2
    jbe short .branch_75
    jmp short .branch_7c
.branch_6b:
    push strict dword STATE_221_W2
    jmp near .branch_e5
.branch_75:
    push strict dword STATE_272_W2
    jmp short .branch_e5
.branch_7c:
    push strict dword STATE_2C3_W2
    jmp short .branch_e5
.branch_83:
    push strict dword STATE_314_W2
    jmp short .branch_e5
.branch_8a:
    push strict dword STATE_365_W2
    jmp short .branch_e5
.branch_91:
    push strict dword STATE_3B6_W2
    jmp short .branch_e5
.branch_98:
    push strict dword STATE_407_W2
    jmp short .branch_e5
.branch_9f:
    mov eax, edx
    call FUNCTION_1D524
    shr eax, 1
    mov ecx, 0x24
    sub ecx, eax
    mov eax, ecx
    lea ecx, [esp + 4]
    add eax, ecx
    call FUNCTION_1D4EC
    lea eax, [esp + 4]
    push eax
    jmp short .branch_e5
.branch_c3:
    mov eax, edx
    call FUNCTION_1D524
    shr eax, 1
    mov ecx, 0x24
    sub ecx, eax
    mov eax, ecx
    lea ecx, [esp + 4]
    add eax, ecx
    call FUNCTION_1D4EC
    lea eax, [esp + 4]
    push eax
.branch_e5:
    push strict dword STATE_91E0_W2
    call FUNCTION_1D1CB
    add esp, 8
.branch_f2:
    mov eax, 3
    int 0x10
    push strict dword STATE_458_W2
    call FUNCTION_1BC6E
    add esp, 4
    xor ebp, ebp
.branch_108:
    xor edx, edx
.branch_10a:
    mov esi, ebx
    mov edi, ebp
    shl edi, 2
    add edi, ebp
    shl edi, 4
    inc ebx
    add edi, edx
    add edi, edi
    mov eax, dword [STATE_342E_W2]
    mov cl, byte [esi + STATE_3432_W2]
    mov byte [edi + eax], cl
    mov eax, ebx
    inc ebx
    mov esi, dword [STATE_342E_W2]
    mov al, byte [eax + STATE_3432_W2]
    mov byte [edi + esi + 1], al
    inc edx
    cmp edx, 0x50
    jl short .branch_10a
    inc ebp
    cmp ebp, 8
    jl short .branch_108
    xor ebx, ebx
    mov edx, 4
.branch_14f:
    mov esi, ebx
    lea ecx, [edx + edx]
    mov eax, dword [STATE_342E_W2]
    inc ebx
    add eax, ecx
    mov cl, byte [esi + STATE_91E0_W2]
    mov byte [eax + 0x280], cl
    inc edx
    cmp edx, 0x4c
    jl short .branch_14f
    cmp word [esp], 0x63
    je short .branch_1b4
    cmp word [STATE_15E3_W2], 0
    je short .branch_19c
    mov eax, 0x3e8
    call FUNCTION_76D1
    xor eax, eax
    xor edx, edx
    call FUNCTION_8391
    call FUNCTION_52A
    call FUNCTION_E082
.branch_19c:
    cmp dword [STATE_1530_W2], 0
    je short .branch_1aa
    call FUNCTION_1AEAD
.branch_1aa:
    mov eax, 0x63
    jmp near FUNCTION_1BC93
.branch_1b4:
    cmp byte [STATE_9D5B9_W4], 0
    jne short .branch_1ea
    cmp byte [STATE_9D5D4_W4], 0
    jne short .branch_1ea
    cmp byte [STATE_9D654_W4], 0
    jne short .branch_1ea
    cmp byte [STATE_9D5F1_W4], 0
    jne short .branch_1ea
    cmp byte [STATE_9D5F0_W4], 0
    jne short .branch_1ea
    cmp byte [STATE_9D5D5_W4], 0
    je short .branch_1b4
.branch_1ea:
    add esp, 0x58
    jmp near FUNCTION_1275
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x18
    mov dword [STATE_EDDBC_W4], 0x11
    mov dword [STATE_EDDAC_W4], 0
    push strict dword STATE_AFDC_W2
    push strict dword STATE_AFB4_W2
    xor eax, eax
    mov edx, STATE_71B0_W2
    mov ebx, STATE_71B8_W2
    mov ecx, STATE_71C0_W2
    call FUNCTION_1C96
    cmp eax, -1
    jne short .branch_243
    mov eax, 1
    mov edx, STATE_BC_W2
    call .branch_0
.branch_243:
    cmp byte [STATE_15EA_W2], 1
    je short .branch_286
    mov dword [STATE_71B0_W2], 0xdc0d
    mov dword [STATE_71B8_W2], 0xffff85bc
    mov dword [STATE_71C0_W2], 0
    mov word [STATE_AFB4_W2], 0x200
    mov word [STATE_AFDC_W2], 0xa4
    mov dword [STATE_C6B74_W4], 0
.branch_286:
    call FUNCTION_18E2C
    mov word [STATE_153F_W2], 0x11
    mov dword [esp + 0x10], 0
.branch_29c:
    mov edx, dword [esp + 0x10]
    mov eax, dword [STATE_71B0_W2]
    mov dword [edx*4 + STATE_71B0_W2], eax
    mov eax, dword [STATE_71B8_W2]
    mov dword [edx*4 + STATE_71B8_W2], eax
    mov eax, dword [STATE_71C0_W2]
    mov dword [edx*4 + STATE_71C0_W2], eax
    mov eax, edx
    mov bx, word [STATE_AFB4_W2]
    mov word [nosplit edx*2 + STATE_AFB4_W2], bx
    mov bx, word [STATE_AFDC_W2]
    mov word [nosplit edx*2 + STATE_AFDC_W2], bx
    mov word [nosplit edx*2 + STATE_AFD8_W2], bx
    mov dword [edx*4 + STATE_71D8_W2], 0x64
    mov dword [edx*4 + STATE_71A0_W2], 0
    mov byte [edx + STATE_B332_W2], 3
    mov word [nosplit edx*2 + STATE_AFA4_W2], 0xffff
    mov dword [edx*4 + STATE_71D0_W2], 0x300
    mov word [nosplit edx*2 + STATE_AFC4_W2], 0
    mov word [nosplit edx*2 + STATE_AFD4_W2], 0xffff
    mov byte [edx + STATE_B338_W2], 0
    mov byte [edx + STATE_B336_W2], 0
    mov byte [edx + STATE_B334_W2], 0
    mov word [nosplit edx*2 + STATE_AFA0_W2], 0x140
    mov word [nosplit edx*2 + STATE_B0B0_W2], 0
    mov dword [edx*4 + STATE_92C8_W2], 0x64
    mov dx, word [STATE_153F_W2]
    mov word [nosplit eax*2 + STATE_B0A4_W2], dx
    mov word [nosplit eax*2 + STATE_B090_W2], 0xa0
    mov word [nosplit eax*2 + STATE_B094_W2], 0xa0
    mov word [nosplit eax*2 + STATE_B068_W2], dx
    mov word [nosplit eax*2 + STATE_B064_W2], 6
    mov word [nosplit eax*2 + STATE_B060_W2], 0xd
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 2
    jl near .branch_29c
    call FUNCTION_6969
    mov dword [esp + 0x10], 0
.branch_3c1:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_B360_W2], 0
    mov byte [eax + STATE_B35A_W2], 0
    mov byte [eax + STATE_B354_W2], 0
    mov word [nosplit eax*2 + STATE_B310_W2], 0
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 3
    jl short .branch_3c1
    mov dword [esp + 0x10], 0
.branch_3f7:
    mov eax, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_AF98_W2], 0
    mov word [nosplit eax*2 + STATE_AF7C_W2], 0xffff
    mov word [nosplit eax*2 + STATE_AF74_W2], 0
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], 2
    jl short .branch_3f7
    mov word [STATE_B32A_W2], 0
    mov word [STATE_B328_W2], 0
    mov word [STATE_B324_W2], 0
    mov word [STATE_B322_W2], 0
    mov word [STATE_B320_W2], 0
    mov word [STATE_B31E_W2], 0
    mov word [STATE_B31C_W2], 0
    mov dword [esp + 0x10], 0
    jmp near .branch_ddc
.branch_470:
    mov ebx, dword [esp + 0x10]
    shl ebx, 5
    mov edi, dword [ebx + STATE_C56D4_W4]
    and edi, strict dword 0xffff
    cmp edi, 0xc
    jb short .branch_4b0
    jbe near .branch_53a
    cmp edi, 0xe
    jb near .branch_7ee
    jbe near .branch_9ba
    cmp edi, 0xf
    jbe near .branch_a9c
    cmp edi, 0x50
    je short .branch_4c3
    jmp near .branch_dd8
.branch_4b0:
    cmp edi, 0xa
    jb short .branch_4b9
    jbe short .branch_4f4
    jmp short .branch_517
.branch_4b9:
    cmp edi, 4
    je short .branch_4d1
    jmp near .branch_dd8
.branch_4c3:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF4C_W2], eax
    jmp near .branch_dd8
.branch_4d1:
    mov dx, word [STATE_B324_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_63C0_W2], bx
    inc edx
    mov word [STATE_B324_W2], dx
    jmp near .branch_dd8
.branch_4f4:
    mov dx, word [STATE_B32A_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_6EE0_W2], bx
    inc edx
    mov word [STATE_B32A_W2], dx
    jmp near .branch_dd8
.branch_517:
    mov dx, word [STATE_B328_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_6EC0_W2], bx
    inc edx
    mov word [STATE_B328_W2], dx
    jmp near .branch_dd8
.branch_53a:
    mov dword [esp + 8], 0x7fffffff
    mov dword [esp + 0xc], 0x7fffffff
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov di, word [ebx + STATE_C56B8_W4]
    mov ax, word [ebx + STATE_C56BA_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp short .branch_5d6
.branch_573:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_588
    mov dword [esp + 8], edx
.branch_588:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp + 0xc]
    jge short .branch_59d
    mov dword [esp + 0xc], edx
.branch_59d:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_5b2
    mov dword [esp + 4], edx
.branch_5b2:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp]
    jle short .branch_5c5
    mov dword [esp], edx
.branch_5c5:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CD6D4_W4], 3
    jne short .branch_5d5
    mov esi, ebx
.branch_5d5:
    inc ebx
.branch_5d6:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_573
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CD6B8_W4]
    cmp eax, dword [esp + 8]
    jne short .branch_601
    movsx eax, word [STATE_B322_W2]
    mov word [nosplit eax*2 + STATE_6360_W2], 0xfff0
.branch_601:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CD6BC_W4]
    cmp eax, dword [esp + 0xc]
    jne short .branch_623
    movsx eax, word [STATE_B322_W2]
    mov word [nosplit eax*2 + STATE_6350_W2], 0xfff0
.branch_623:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CD6B8_W4]
    cmp eax, dword [esp + 4]
    jne short .branch_645
    movsx eax, word [STATE_B322_W2]
    mov word [nosplit eax*2 + STATE_6360_W2], 0x10
.branch_645:
    mov eax, esi
    shl eax, 5
    mov eax, dword [eax + STATE_CD6BC_W4]
    cmp eax, dword [esp]
    jne short .branch_666
    movsx eax, word [STATE_B322_W2]
    mov word [nosplit eax*2 + STATE_6350_W2], 0x10
.branch_666:
    movsx eax, di
    shl eax, 5
    mov dx, word [eax + STATE_CD6CC_W4]
    movsx eax, word [STATE_B322_W2]
    mov dword [eax*4 + STATE_6420_W2], 0x7fffffff
    mov dword [eax*4 + STATE_6460_W2], 0x7fffffff
    mov dword [eax*4 + STATE_6440_W2], 0x80000000
    mov dword [eax*4 + STATE_6480_W2], 0x80000000
    movsx eax, dx
    shl eax, 5
    mov di, word [eax + STATE_C56B8_W4]
    mov ax, word [eax + STATE_C56BA_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp near .branch_756
.branch_6c9:
    movsx edx, word [STATE_B322_W2]
    shl edx, 2
    mov eax, ebx
    shl eax, 5
    mov ecx, dword [eax + STATE_CD6B8_W4]
    cmp ecx, dword [edx + STATE_6420_W2]
    jge short .branch_6ec
    mov dword [edx + STATE_6420_W2], ecx
.branch_6ec:
    mov edx, ebx
    shl edx, 5
    movsx eax, word [STATE_B322_W2]
    shl eax, 2
    mov ecx, dword [edx + STATE_CD6BC_W4]
    cmp ecx, dword [eax + STATE_6460_W2]
    jge short .branch_70f
    mov dword [eax + STATE_6460_W2], ecx
.branch_70f:
    movsx edx, word [STATE_B322_W2]
    shl edx, 2
    mov eax, ebx
    shl eax, 5
    mov ecx, dword [eax + STATE_CD6B8_W4]
    cmp ecx, dword [edx + STATE_6440_W2]
    jle short .branch_732
    mov dword [edx + STATE_6440_W2], ecx
.branch_732:
    mov eax, ebx
    shl eax, 5
    movsx edx, word [STATE_B322_W2]
    shl edx, 2
    mov ecx, dword [eax + STATE_CD6BC_W4]
    cmp ecx, dword [edx + STATE_6480_W2]
    jle short .branch_755
    mov dword [edx + STATE_6480_W2], ecx
.branch_755:
    inc ebx
.branch_756:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_6c9
    movsx eax, word [STATE_B322_W2]
    mov ebx, dword [esp + 0x10]
    shl ebx, 5
    movzx edx, word [ebx + STATE_C56B8_W4]
    shl edx, 5
    mov ecx, dword [edx + STATE_CD6B8_W4]
    sub ecx, dword [esp + 8]
    add dword [eax*4 + STATE_6420_W2], ecx
    mov ecx, dword [edx + STATE_CD6BC_W4]
    sub ecx, dword [esp + 0xc]
    add dword [eax*4 + STATE_6460_W2], ecx
    mov ecx, dword [esp + 4]
    sub ecx, dword [edx + STATE_CD6B8_W4]
    sub dword [eax*4 + STATE_6440_W2], ecx
    mov ecx, dword [esp]
    sub ecx, dword [edx + STATE_CD6BC_W4]
    sub dword [eax*4 + STATE_6480_W2], ecx
    mov edx, dword [ebx + STATE_C56CC_W4]
    mov dword [eax*4 + STATE_6230_W2], edx
    mov dx, word [STATE_B322_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_63B0_W2], bx
    inc edx
    mov word [STATE_B322_W2], dx
    jmp near .branch_dd8
.branch_7ee:
    mov di, word [ebx + STATE_C56B8_W4]
    mov ax, word [ebx + STATE_C56BA_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp near .branch_9a8
.branch_80b:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CD6D4_W4], 4
    jne near .branch_9a7
    movsx ecx, word [eax + STATE_CD6C0_W4]
    shl ecx, 5
    movsx edi, word [ecx + STATE_CD6C0_W4]
    shl edi, 5
    movsx esi, word [edi + STATE_CD6C0_W4]
    shl esi, 5
    movsx esi, word [esi + STATE_CD6C0_W4]
    shl esi, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esi + STATE_CD6B8_W4]
    jne short .branch_8be
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esi + STATE_CD6BC_W4]
    jne short .branch_8be
    movsx ebp, word [STATE_B320_W2]
    mov edx, ebp
    shl edx, 4
    mov word [edx + STATE_64A0_W2], bx
    mov ax, word [eax + STATE_CD6C0_W4]
    mov word [edx + STATE_64A2_W2], ax
    mov ax, word [ecx + STATE_CD6C0_W4]
    mov word [edx + STATE_64A4_W2], ax
    mov ax, word [edi + STATE_CD6C0_W4]
    mov word [edx + STATE_64A6_W2], ax
    mov word [nosplit ebp*2 + STATE_6290_W2], 0x600
    mov word [nosplit ebp*2 + STATE_6370_W2], 0
    mov word [nosplit ebp*2 + STATE_6310_W2], 0xffff
    jmp short .branch_937
.branch_8be:
    mov edx, ebx
    shl edx, 5
    movsx eax, word [STATE_B320_W2]
    shl eax, 4
    mov dx, word [edx + STATE_CD6C0_W4]
    mov word [eax + STATE_64A0_W2], dx
    mov word [eax + STATE_64A2_W2], bx
    mov eax, ebx
    call FUNCTION_13FB1
    mov edx, eax
    movsx eax, word [STATE_B320_W2]
    shl eax, 4
    mov word [eax + STATE_64A4_W2], dx
    movsx eax, dx
    call FUNCTION_13FB1
    mov edx, eax
    movsx ecx, word [STATE_B320_W2]
    mov eax, ecx
    shl eax, 4
    mov word [eax + STATE_64A6_W2], dx
    mov word [nosplit ecx*2 + STATE_6290_W2], 0x200
    mov word [nosplit ecx*2 + STATE_6370_W2], 0
    mov word [nosplit ecx*2 + STATE_6310_W2], 1
.branch_937:
    xor esi, esi
    movsx ecx, word [STATE_B320_W2]
.branch_940:
    mov edx, ecx
    shl edx, 4
    mov eax, esi
    movsx edx, word [nosplit edx + eax*2 + STATE_64A0_W2]
    shl edx, 5
    mov edi, ecx
    shl edi, 5
    shl eax, 2
    add eax, edi
    mov edi, dword [edx + STATE_CD6B8_W4]
    mov dword [eax + STATE_66A0_W2], edi
    mov edx, dword [edx + STATE_CD6BC_W4]
    mov dword [eax + STATE_6AA0_W2], edx
    inc esi
    cmp esi, 4
    jl short .branch_940
    mov eax, dword [esp + 0x10]
    mov word [nosplit ecx*2 + STATE_63E0_W2], ax
    mov ax, word [nosplit ecx*2 + STATE_6370_W2]
    mov word [nosplit ecx*2 + STATE_6250_W2], ax
    mov word [nosplit ecx*2 + STATE_62D0_W2], 0
    inc word [STATE_B320_W2]
.branch_9a7:
    inc ebx
.branch_9a8:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_80b
    jmp near .branch_dd8
.branch_9ba:
    mov di, word [ebx + STATE_C56B8_W4]
    mov ax, word [ebx + STATE_C56BA_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    mov dword [esp + 8], 0
    mov dword [esp + 0xc], 0
    movsx ebx, di
    jmp short .branch_9fe
.branch_9e4:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    add dword [esp + 8], edx
    mov eax, dword [eax + STATE_CD6BC_W4]
    add dword [esp + 0xc], eax
    inc ebx
.branch_9fe:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_9e4
    movsx edx, di
    sub eax, edx
    lea ecx, [eax + 1]
    mov eax, dword [esp + 8]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    movsx ebx, word [STATE_B31E_W2]
    mov dword [ebx*4 + STATE_59C8_W2], eax
    mov eax, dword [esp + 0xc]
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [ebx*4 + STATE_59D0_W2], eax
    xor esi, esi
    movsx ecx, word [STATE_B31E_W2]
.branch_a43:
    movsx edx, di
    add edx, esi
    shl edx, 5
    mov eax, ecx
    shl eax, 2
    sub eax, ecx
    shl eax, 4
    mov ebx, esi
    shl ebx, 2
    add eax, ebx
    mov ebx, dword [edx + STATE_CD6B8_W4]
    mov dword [eax + STATE_5A68_W2], ebx
    mov edx, dword [edx + STATE_CD6BC_W4]
    mov dword [eax + STATE_5AC8_W2], edx
    inc esi
    cmp esi, 0xc
    jl short .branch_a43
    mov eax, dword [esp + 0x10]
    mov word [nosplit ecx*2 + STATE_AF78_W2], ax
    mov word [nosplit ecx*2 + STATE_AF70_W2], 0
    inc word [STATE_B31E_W2]
    jmp near .branch_dd8
.branch_a9c:
    movsx edx, word [STATE_B31C_W2]
    mov eax, edx
    shl eax, 8
    mov ecx, dword [esp + 0x10]
    mov word [eax + STATE_5C18_W2], cx
    mov dword [edx*4 + STATE_5B28_W2], 0
    mov dword [esp + 8], 0x7fffffff
    mov dword [esp + 0xc], 0x7fffffff
    mov dword [esp + 4], 0x80000000
    mov dword [esp], 0x80000000
    mov di, word [ebx + STATE_C56B8_W4]
    mov ax, word [ebx + STATE_C56BA_W4]
    add eax, edi
    dec eax
    mov dword [esp + 0x14], eax
    movsx ebx, di
    jmp short .branch_b4a
.branch_af7:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 8]
    jge short .branch_b0c
    mov dword [esp + 8], edx
.branch_b0c:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp + 0xc]
    jge short .branch_b21
    mov dword [esp + 0xc], edx
.branch_b21:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 4]
    jle short .branch_b36
    mov dword [esp + 4], edx
.branch_b36:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp]
    jle short .branch_b49
    mov dword [esp], edx
.branch_b49:
    inc ebx
.branch_b4a:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle short .branch_af7
    movsx ebx, di
    jmp near .branch_bdf
.branch_b5b:
    mov eax, ebx
    shl eax, 5
    cmp dword [eax + STATE_CD6D4_W4], 5
    jne near .branch_bde
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 8]
    jle short .branch_bb2
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp + 0xc]
    jle short .branch_bb2
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 4]
    jge short .branch_bb2
    mov edx, dword [eax + STATE_CD6BC_W4]
    cmp edx, dword [esp]
    jge short .branch_bb2
    movsx edx, word [STATE_B31C_W2]
    mov eax, dword [eax + STATE_CD6B8_W4]
    mov dword [edx*4 + STATE_6218_W2], eax
    jmp short .branch_bde
.branch_bb2:
    mov edx, ebx
    shl edx, 5
    movsx ecx, word [STATE_B31C_W2]
    mov eax, ecx
    mov edi, dword [ecx*4 + STATE_5B28_W2]
    shl ecx, 5
    mov edx, dword [edx + STATE_CD6B8_W4]
    mov dword [ecx + edi*4 + STATE_5B58_W2], edx
    inc dword [eax*4 + STATE_5B28_W2]
.branch_bde:
    inc ebx
.branch_bdf:
    movsx eax, word [esp + 0x14]
    cmp ebx, eax
    jle near .branch_b5b
    mov ebx, 1
    jmp short .branch_c35
.branch_bf3:
    xor esi, esi
    jmp short .branch_c30
.branch_bf7:
    movsx eax, word [STATE_B31C_W2]
    shl eax, 5
    mov edx, ebx
    shl edx, 2
    add edx, eax
    mov ecx, esi
    shl ecx, 2
    add eax, ecx
    mov ecx, dword [edx + STATE_5B58_W2]
    cmp ecx, dword [eax + STATE_5B58_W2]
    jge short .branch_c2f
    mov edi, dword [eax + STATE_5B58_W2]
    mov dword [edx + STATE_5B58_W2], edi
    mov dword [eax + STATE_5B58_W2], ecx
.branch_c2f:
    inc esi
.branch_c30:
    cmp esi, ebx
    jl short .branch_bf7
    inc ebx
.branch_c35:
    movsx eax, word [STATE_B31C_W2]
    shl eax, 2
    cmp ebx, dword [eax + STATE_5B28_W2]
    jl short .branch_bf3
    mov dword [eax + STATE_5B40_W2], 0
    xor ebx, ebx
    jmp short .branch_c93
.branch_c55:
    mov ecx, eax
    shl ecx, 5
    mov eax, ebx
    mov eax, dword [ecx + eax*4 + STATE_5B58_W2]
    sub eax, dword [edx + STATE_6218_W2]
    call FUNCTION_1D81D
    mov edi, eax
    mov eax, dword [edx + STATE_5B40_W2]
    mov eax, dword [ecx + eax*4 + STATE_5B58_W2]
    sub eax, dword [edx + STATE_6218_W2]
    call FUNCTION_1D81D
    cmp edi, eax
    jge short .branch_c92
    mov dword [edx + STATE_5B40_W2], ebx
.branch_c92:
    inc ebx
.branch_c93:
    movsx eax, word [STATE_B31C_W2]
    mov edx, eax
    shl edx, 2
    cmp ebx, dword [edx + STATE_5B28_W2]
    jl short .branch_c55
    mov ebx, dword [esp + 8]
    mov dword [edx + STATE_59F0_W2], ebx
    mov ebx, dword [esp + 0xc]
    mov dword [edx + STATE_5A20_W2], ebx
    mov ebx, dword [esp + 4]
    mov dword [edx + STATE_5A08_W2], ebx
    mov ebx, dword [esp]
    mov dword [edx + STATE_5A38_W2], ebx
    mov word [nosplit eax*2 + STATE_AF80_W2], 1
    xor ebx, ebx
    jmp near .branch_da5
.branch_cdf:
    cmp ebx, dword [esp + 0x10]
    je near .branch_da4
    mov ecx, ebx
    shl ecx, 5
    mov di, word [ecx + STATE_C56B8_W4]
    movsx edx, di
    shl edx, 5
    movsx eax, word [STATE_B31C_W2]
    shl eax, 2
    mov edi, dword [edx + STATE_CD6B8_W4]
    cmp edi, dword [eax + STATE_59F0_W2]
    jle near .branch_da4
    mov edi, dword [edx + STATE_CD6BC_W4]
    cmp edi, dword [eax + STATE_5A20_W2]
    jle near .branch_da4
    mov edi, dword [edx + STATE_CD6B8_W4]
    cmp edi, dword [eax + STATE_5A08_W2]
    jge short .branch_da4
    mov edx, dword [edx + STATE_CD6BC_W4]
    cmp edx, dword [eax + STATE_5A38_W2]
    jge short .branch_da4
    cmp dword [ecx + STATE_C56D4_W4], 0x10
    jne short .branch_d58
    mov dword [ecx + STATE_C56D4_W4], 0x11
.branch_d58:
    mov eax, ebx
    shl eax, 5
    mov edx, dword [esp + 0x10]
    shl edx, 5
    mov ecx, dword [eax + STATE_C56CC_W4]
    cmp ecx, dword [edx + STATE_C56CC_W4]
    je short .branch_d80
    or byte [eax + STATE_C56BC_W4], 0x40
    or byte [eax + STATE_C56C8_W4], 0x40
.branch_d80:
    movsx edx, word [STATE_B31C_W2]
    mov eax, edx
    movsx ecx, word [nosplit edx*2 + STATE_AF80_W2]
    shl edx, 8
    mov word [nosplit edx + ecx*2 + STATE_5C18_W2], bx
    inc word [nosplit eax*2 + STATE_AF80_W2]
.branch_da4:
    inc ebx
.branch_da5:
    movsx eax, word [STATE_EEE82_W4]
    cmp ebx, eax
    jl near .branch_cdf
    movsx eax, word [STATE_B31C_W2]
    mov dword [eax*4 + STATE_5A50_W2], 0x40
    mov dword [eax*4 + STATE_59D8_W2], 0x960
    inc word [STATE_B31C_W2]
.branch_dd8:
    inc dword [esp + 0x10]
.branch_ddc:
    movsx eax, word [STATE_EEE82_W4]
    cmp eax, dword [esp + 0x10]
    jg near .branch_470
    mov word [STATE_B326_W2], 0
    mov dword [esp + 0x10], 0
    jmp near .branch_eb5
.branch_e03:
    mov eax, dword [esp + 0x10]
    shl eax, 5
    mov eax, dword [eax + STATE_CD6D4_W4]
    cmp eax, 0x79
    jb short .branch_e3e
    jbe near .branch_e87
    cmp eax, 0x7c
    jb short .branch_e34
    jbe near .branch_e9d
    cmp eax, 0x7d
    je near .branch_ea8
    jmp near .branch_eb1
.branch_e34:
    cmp eax, 0x7b
    je short .branch_e92
    jmp near .branch_eb1
.branch_e3e:
    cmp eax, 0x66
    jb short .branch_e4c
    jbe short .branch_e71
    cmp eax, 0x67
    je short .branch_e7c
    jmp short .branch_eb1
.branch_e4c:
    cmp eax, 1
    jne short .branch_eb1
    mov dx, word [STATE_B326_W2]
    movsx eax, dx
    mov ebx, dword [esp + 0x10]
    mov word [nosplit eax*2 + STATE_6EA0_W2], bx
    inc edx
    mov word [STATE_B326_W2], dx
    jmp short .branch_eb1
.branch_e71:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF64_W2], eax
    jmp short .branch_eb1
.branch_e7c:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF60_W2], eax
    jmp short .branch_eb1
.branch_e87:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF68_W2], eax
    jmp short .branch_eb1
.branch_e92:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF6C_W2], eax
    jmp short .branch_eb1
.branch_e9d:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF48_W2], eax
    jmp short .branch_eb1
.branch_ea8:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF54_W2], eax
.branch_eb1:
    inc dword [esp + 0x10]
.branch_eb5:
    movsx eax, word [STATE_EEE80_W4]
    cmp eax, dword [esp + 0x10]
    jg near .branch_e03
    mov dword [esp + 0x10], 0
.branch_ece:
    mov eax, dword [esp + 0x10]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    shl ebx, 3
    cmp word [ebx + STATE_9D6D6_W4], 0x20
    jge near .branch_1071
    mov ax, word [ebx + STATE_9D6C8_W4]
    cmp ax, strict word 0x600
    jb short .branch_f2b
    jbe short .branch_f55
    cmp ax, strict word 0x700
    jb short .branch_f20
    jbe short .branch_f72
    cmp ax, strict word 0x800
    jb near .branch_1011
    jbe near .branch_f9b
    cmp ax, strict word 0x900
    je near .branch_fb5
    jmp near .branch_1011
.branch_f20:
    cmp ax, strict word 0x640
    je short .branch_f72
    jmp near .branch_1011
.branch_f2b:
    cmp ax, strict word 0x33
    jb short .branch_f46
    jbe near .branch_1008
    cmp ax, strict word 0x582
    je near .branch_fee
    jmp near .branch_1011
.branch_f46:
    cmp ax, strict word 0x32
    je near .branch_fcf
    jmp near .branch_1011
.branch_f55:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D01
    mov dword [ebx + STATE_9D6D8_W4], 0x18
    jmp near .branch_1011
.branch_f72:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D01
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov dword [eax*8 + STATE_9D6D8_W4], 0x30
    jmp near .branch_1011
.branch_f9b:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D01
    mov dword [ebx + STATE_9D6D8_W4], 0x48
    jmp short .branch_1011
.branch_fb5:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D01
    mov dword [ebx + STATE_9D6D8_W4], 0xf0
    jmp short .branch_1011
.branch_fcf:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF50_W2], eax
    mov edx, 2
    call FUNCTION_12D01
    mov dword [ebx + STATE_9D6D8_W4], 0x64
    jmp short .branch_1011
.branch_fee:
    mov eax, dword [esp + 0x10]
    mov edx, 2
    call FUNCTION_12D01
    mov dword [ebx + STATE_9D6D8_W4], 0x270f
    jmp short .branch_1011
.branch_1008:
    mov eax, dword [esp + 0x10]
    mov dword [STATE_AF50_W2], eax
.branch_1011:
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov ax, word [eax*8 + STATE_9D6C8_W4]
    cmp ax, strict word 0x640
    jb short .branch_104a
    jbe short .branch_105e
    cmp ax, strict word 0x700
    jb short .branch_1044
    jbe short .branch_105e
    cmp ax, strict word 0x800
    jb short .branch_1071
    jbe short .branch_105e
    cmp ax, strict word 0x900
.branch_1040:
    je short .branch_105e
    jmp short .branch_1071
.branch_1044:
    cmp ax, strict word 0x6a4
    jmp short .branch_1040
.branch_104a:
    cmp ax, strict word 0x582
    jb short .branch_1058
    jbe short .branch_105e
    cmp ax, strict word 0x600
    jmp short .branch_1040
.branch_1058:
    cmp ax, strict word 0x32
    jne short .branch_1071
.branch_105e:
    mov edx, dword [esp + 0x10]
    mov eax, edx
    shl eax, 2
    add eax, edx
    or byte [eax*8 + STATE_9D6C4_W4], 1
.branch_1071:
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x400
    jl near .branch_ece
    mov dword [esp + 0x10], 0
.branch_108b:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_85198_W4], 0xff
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x80
    jl short .branch_108b
    mov dword [esp + 0x10], 0
.branch_10ac:
    mov eax, dword [esp + 0x10]
    mov byte [eax + STATE_84F98_W4], 0xff
    inc dword [esp + 0x10]
    cmp dword [esp + 0x10], strict dword 0x80
    jl short .branch_10ac
    mov eax, dword [STATE_B0B8_W2]
    mov dword [STATE_AF94_W2], eax
    movsx edx, word [STATE_33F6_W2]
    movsx edx, word [nosplit edx*2 + STATE_AFA0_W2]
    mov eax, edx
    sar eax, 1
    mov ebx, 0xa0
    sub ebx, eax
    mov dword [esp + 8], ebx
    lea eax, [ebx + edx - 1]
    mov dword [esp + 4], eax
    imul edx, edx, 0xc8
    mov ebx, 0x140
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    sar edx, 1
    mov ebx, 0x64
    sub ebx, edx
    mov dword [esp + 0xc], ebx
    add eax, ebx
    dec eax
    mov dword [esp], eax
    mov eax, dword [esp + 8]
    mov edx, ebx
    mov ebx, dword [esp + 4]
    mov ecx, dword [esp]
    call FUNCTION_18D39
    add esp, 0x18
    jmp near FUNCTION_656B
%endif
