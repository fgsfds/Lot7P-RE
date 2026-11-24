bits 32

; Edition-specific interface/input controls and shared continuations.
early_interface_controls:
%if EDITION == 0
.branch_0:
    cmp word [STATE_175B_W2], 0
    jne near .branch_cd
    cmp word [STATE_176F_W2], 9
    je near .branch_cd
    movsx eax, word [STATE_EC5B6_W4]
    movsx eax, word [nosplit eax*2 + STATE_872C_W2]
    shl eax, 5
    cmp dword [eax + STATE_C2E18_W4], strict dword 0xffff
    je near .branch_cd
    cmp word [STATE_EC5B8_W4], 1
    jg short .branch_0
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_AE6B
    mov ax, word [STATE_176F_W2]
    cmp ax, strict word 4
    jb short .branch_7e
    jbe short .branch_b5
    cmp ax, strict word 8
    jb short .branch_76
    jbe short .branch_c1
    cmp ax, strict word 9
    je near .branch_1f4
    jmp short .branch_0
.branch_76:
    cmp ax, strict word 6
    je short .branch_b5
    jmp short .branch_0
.branch_7e:
    test ax, ax
    jbe short .branch_8e
    cmp ax, strict word 1
    je short .branch_a9
    jmp near .branch_0
.branch_8e:
    cmp word [STATE_87DC_W2], 0
    jle short .branch_9f
    xor eax, eax
    call FUNCTION_C546
.branch_9f:
    call FUNCTION_C479
    jmp near .branch_0
.branch_a9:
    xor eax, eax
    call FUNCTION_B5B0
    jmp near .branch_0
.branch_b5:
    xor eax, eax
    call FUNCTION_BB05
    jmp near .branch_0
.branch_c1:
    xor eax, eax
    call FUNCTION_B838
    jmp near .branch_0
.branch_cd:
    cmp word [STATE_175B_W2], 0
    jle short .branch_14c
    cmp word [STATE_175B_W2], 4
    jge short .branch_14c
    call .branch_39a
    call .branch_5fe
    test eax, eax
    je near .branch_1aa
    call FUNCTION_2473C
    mov word [STATE_1767_W2], 0xffff
    mov eax, 0xe
    mov edx, 1
    mov ebx, 0x64
    call FUNCTION_F3A5
    mov eax, 0x13
    int 0x10
    mov eax, STATE_2B2_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_230E2
    mov eax, STATE_2BF_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_230E2
    mov word [STATE_1771_W2], 4
    jmp near .branch_231
.branch_14c:
    cmp word [STATE_175B_W2], 7
    jne short .branch_1aa
    mov ax, word [STATE_1836_W2]
    mov word [STATE_175D_W2], ax
    mov ax, word [STATE_1830_W2]
    mov word [STATE_175F_W2], ax
    mov ax, word [STATE_1832_W2]
    mov word [STATE_1761_W2], ax
    mov ax, word [STATE_1834_W2]
    mov word [STATE_1763_W2], ax
    mov word [STATE_175B_W2], 0
    mov word [STATE_1830_W2], 0
    mov word [STATE_1832_W2], 0
    mov word [STATE_1834_W2], 0
.branch_1aa:
    cmp word [STATE_176F_W2], 9
    je short .branch_1f4
    mov eax, 0x7d0
    call FUNCTION_F401
    mov eax, STATE_48E4_W2
    call FUNCTION_25A2
    call FUNCTION_D06D
    call FUNCTION_16A02
    mov dword [STATE_8808_W2], 0
    mov word [STATE_1767_W2], 0xffff
    mov dword [STATE_8798_W2], 0
    jmp near FUNCTION_E96
.branch_1f4:
    cmp word [STATE_1771_W2], 4
    jne short .branch_227
    call FUNCTION_2473C
    mov word [STATE_1767_W2], 0xffff
    mov eax, 0xe
    mov edx, 1
    mov ebx, 0x64
    call FUNCTION_F3A5
    mov eax, 0x13
    int 0x10
.branch_227:
    cmp word [STATE_1771_W2], 4
    jne short .branch_282
.branch_231:
    mov eax, STATE_2CC_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_230E2
    mov eax, 0x85
    call FUNCTION_1D9
.branch_24c:
    cmp byte [STATE_9ACFD_W4], 0
    jne short .branch_282
    cmp byte [STATE_9AD18_W4], 0
    jne short .branch_282
    cmp byte [STATE_9AD98_W4], 0
    jne short .branch_282
    cmp byte [STATE_9AD35_W4], 0
    jne short .branch_282
    cmp byte [STATE_9AD34_W4], 0
    jne short .branch_282
    cmp byte [STATE_9AD19_W4], 0
    je short .branch_24c
.branch_282:
    xor eax, eax
.branch_284:
    inc eax
    cmp eax, strict dword 0x10000
    jl short .branch_284
    cmp word [STATE_167E_W2], 0
    je short .branch_2b0
    xor eax, eax
    mov edx, 0x7d0
    call FUNCTION_249F8
.branch_2a2:
    call FUNCTION_24AC0
    test eax, eax
    jne short .branch_2a2
    call FUNCTION_2473C
.branch_2b0:
    xor eax, eax
    xor edx, edx
    call FUNCTION_100CA
    call FUNCTION_532
    call FUNCTION_15DBB
    cmp dword [STATE_16B4_W2], 0
    je short .branch_2d1
    call FUNCTION_22BE6
.branch_2d1:
    mov eax, 3
    int 0x10
    mov eax, dword [STATE_8A58_W2]
    call FUNCTION_25284
    mov eax, dword [STATE_8A5C_W2]
    call FUNCTION_25284
    xor eax, eax
    add esp, 0x18
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_2f7:
    push ecx
    push esi
    push edi
    sub esp, 8
    push eax
    mov edi, edx
    xor esi, esi
    movsx edx, bx
    mov ecx, 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [esp + 4], ax
    test ax, ax
    jne short .branch_320
    mov esi, 1
.branch_320:
    mov ecx, 0x64
    mov eax, ebx
    cwd
    idiv cx
    mov ebx, edx
    movsx edx, dx
    mov ecx, 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [esp + 6], ax
    cmp si, 1
    jne short .branch_352
    test ax, ax
    jne short .branch_352
    mov esi, 2
.branch_352:
    movsx edx, bx
    mov ebx, 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [esp + 8], dx
    jmp short .branch_38d
.branch_368:
    push 2
    movsx ecx, si
    movsx ebx, word [nosplit esp + ecx*2 + 8]
    add ebx, strict dword 0x276
    movsx edx, di
    imul ecx, ecx, 0x14
    movsx eax, word [esp + 4]
    add eax, ecx
    xor ecx, ecx
    call FUNCTION_189FA
    inc esi
.branch_38d:
    cmp si, 3
    jl short .branch_368
    add esp, 0xc
    pop edi
    pop esi
    pop ecx
    ret
.branch_39a:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    call FUNCTION_253BE
    mov edx, eax
    mov ebx, 5
    sar edx, 0x1f
    idiv ebx
    lea ebp, [edx + 0x1c]
    call FUNCTION_253BE
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    add edx, 0x1c
    mov dword [esp], edx
    call FUNCTION_253BE
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    lea esi, [edx + 0x1c]
    call FUNCTION_253BE
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    lea edi, [edx + 0x1c]
    mov eax, 0x3e8
    call FUNCTION_F401
    mov eax, ebx
    mov edx, 1
    mov ebx, 0x3e8
    call FUNCTION_F3A5
    mov eax, 0x5c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    mov eax, dword [STATE_8830_W2]
    call FUNCTION_89
    call FUNCTION_1503B
    xor eax, eax
    xor edx, edx
    mov ebx, 0x13f
    mov ecx, 0xc7
    call FUNCTION_20A72
.branch_432:
    cmp byte [STATE_9ACFD_W4], 0
    jne near .branch_5f6
    cmp byte [STATE_9AD2D_W4], 0
    jne near .branch_5f6
    cmp byte [STATE_9AD35_W4], 0
    jne near .branch_5f6
    cmp byte [STATE_9AD98_W4], 0
    jne near .branch_5f6
    cmp byte [STATE_9AD18_W4], 0
    jne near .branch_5f6
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_189FA
    cmp word [STATE_182C_W2], 3
    jle short .branch_4a1
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x2d4
    xor ecx, ecx
    call FUNCTION_189FA
.branch_4a1:
    push 1
    movsx ebx, word [STATE_1763_W2]
    push ebx
    movsx ecx, word [STATE_1761_W2]
    movsx ebx, word [STATE_175F_W2]
    mov eax, 0xffffffe2
    mov edx, 0x64
    call FUNCTION_B34F
    lea ebx, [ebp + 0x600]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x190000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21375
    movsx ebx, word [STATE_8732_W2]
    mov eax, 0x7d
    xor edx, edx
    call .branch_2f7
    movsx ebx, word [STATE_873E_W2]
    mov eax, 0xc3
    mov edx, 0x13
    call .branch_2f7
    lea ebx, [esi + 0x700]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x4b0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21375
    movsx ebx, word [STATE_8734_W2]
    mov eax, 0x7d
    mov edx, 0x32
    call .branch_2f7
    movsx ebx, word [STATE_8740_W2]
    mov eax, 0xc3
    mov edx, 0x45
    call .branch_2f7
    lea ebx, [edi + 0x800]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x7d0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21375
    movsx ebx, word [STATE_8736_W2]
    mov eax, 0x7d
    mov edx, 0x64
    call .branch_2f7
    movsx ebx, word [STATE_8742_W2]
    mov eax, 0xc3
    mov edx, 0x77
    call .branch_2f7
    mov ebx, dword [esp]
    add ebx, strict dword 0x900
    push ebx
    mov eax, 0x5a0000
    mov edx, 0xaf0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21375
    movsx ebx, word [STATE_8738_W2]
    mov eax, 0x7d
    mov edx, 0x96
    call .branch_2f7
    movsx ebx, word [STATE_8744_W2]
    mov eax, 0xc3
    mov edx, 0xa9
    call .branch_2f7
    call FUNCTION_15ECC
    jmp near .branch_432
.branch_5f6:
    add esp, 4
    jmp near FUNCTION_BAFE
.branch_5fe:
    push ebx
    push edx
    sub esp, 8
    movsx eax, word [STATE_175D_W2]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    movsx edx, word [STATE_175B_W2]
    movzx dx, byte [edx + ebx + STATE_1779_W2]
    test dx, dx
    jne short .branch_62d
    mov edx, 1
    jmp short .branch_63a
.branch_62d:
    cmp dx, 0x63
    jne short .branch_63a
    mov edx, 1
    jmp short .branch_6b5
.branch_63a:
    movsx eax, dx
    mov ebx, eax
    movzx bx, byte [eax + ebx*4 + STATE_1779_W2]
    mov word [STATE_175D_W2], dx
    movsx edx, bx
    mov dword [esp], 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1761_W2], ax
    mov dword [esp + 4], 0x64
    mov eax, ebx
    cwd
    idiv word [esp + 4]
    movsx ebx, dx
    mov dword [esp], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1763_W2], ax
    mov dword [esp], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_175F_W2], dx
    mov word [STATE_175B_W2], 0
    xor edx, edx
.branch_6b5:
    mov eax, edx
    add esp, 8
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x34
    push eax
    cwde
    shl eax, 5
    mov edx, dword [eax + STATE_C2E18_W4]
    and edx, strict dword 0xffff
    mov dword [esp + 8], edx
    mov dx, word [eax + STATE_C2DFC_W4]
    mov dword [esp + 0x30], edx
    add dx, word [eax + STATE_C2DFE_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x34], eax
    mov dword [esp + 0x24], 0
    mov dword [esp + 0x28], 0
    movsx ecx, word [esp + 0x30]
    jmp short .branch_725
.branch_70b:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    add dword [esp + 0x24], edx
    mov eax, dword [eax + STATE_CAE00_W4]
    add dword [esp + 0x28], eax
    inc ecx
.branch_725:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_70b
    movsx edx, word [esp + 0x30]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 0x24]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x24], eax
    mov eax, dword [esp + 0x28]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x28], eax
    cmp dword [esp + 8], 6
    je short .branch_768
    cmp dword [esp + 8], 8
    jne near .branch_85f
.branch_768:
    movsx ebx, word [esp]
    mov edx, ebx
    shl edx, 5
    mov eax, STATE_C2DFC_W4
    add eax, edx
    add eax, 8
    call FUNCTION_1AA8A
    mov ecx, eax
    test eax, eax
    jl short .branch_7f0
    cmp dword [esp + 8], 8
    jne short .branch_79f
    mov eax, dword [edx + STATE_C2E04_W4]
    add eax, dword [edx + STATE_C2E10_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_7a5
.branch_79f:
    mov edx, dword [edx + STATE_C2E10_W4]
.branch_7a5:
    mov esi, ecx
    shl esi, 2
    cmp edx, dword [esi + STATE_8FAFC_W4]
    jne short .branch_7e5
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C2E10_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_1AB23
    shl eax, 5
    mov eax, dword [eax + STATE_C2E04_W4]
    mov dword [esi + STATE_8FAFC_W4], eax
    jmp near .branch_85f
.branch_7e5:
    mov dword [esi + STATE_8FAFC_W4], edx
    jmp near .branch_85f
.branch_7f0:
    mov eax, dword [edx + STATE_C2E04_W4]
    cmp eax, dword [edx + STATE_C2E10_W4]
    jne short .branch_81b
    mov edx, eax
    mov eax, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_1AB23
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C2E04_W4]
    jmp short .branch_834
.branch_81b:
    cmp dword [esp + 8], 8
    jne short .branch_82e
    add eax, dword [edx + STATE_C2E10_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_834
.branch_82e:
    mov edx, dword [edx + STATE_C2E10_W4]
.branch_834:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C2DFC_W4
    add eax, 8
    mov ebx, 0x80
    call FUNCTION_1AAB6
    test eax, eax
    jl short .branch_85f
    mov eax, 0x4a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_85f:
    cmp dword [esp + 8], 7
    je short .branch_871
    cmp dword [esp + 8], 8
    jne near .branch_96e
.branch_871:
    movsx ebx, word [esp]
    mov edx, ebx
    shl edx, 5
    mov eax, STATE_C2DFC_W4
    add eax, edx
    add eax, 0x14
    call FUNCTION_1AA8A
    mov ecx, eax
    test eax, eax
    jl short .branch_8f9
    cmp dword [esp + 8], 8
    jne short .branch_8a8
    mov eax, dword [edx + STATE_C2E04_W4]
    add eax, dword [edx + STATE_C2E10_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_8ae
.branch_8a8:
    mov edx, dword [edx + STATE_C2E04_W4]
.branch_8ae:
    mov esi, ecx
    shl esi, 2
    cmp edx, dword [esi + STATE_8FAFC_W4]
    jne short .branch_8ee
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C2E04_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1AB23
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    mov dword [esi + STATE_8FAFC_W4], eax
    jmp near .branch_96e
.branch_8ee:
    mov dword [esi + STATE_8FAFC_W4], edx
    jmp near .branch_96e
.branch_8f9:
    mov eax, dword [edx + STATE_C2E10_W4]
    cmp eax, dword [edx + STATE_C2E04_W4]
    jne short .branch_924
    mov edx, eax
    mov eax, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1AB23
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    jmp short .branch_943
.branch_924:
    cmp dword [esp + 8], 8
    jne short .branch_93d
    mov eax, dword [edx + STATE_C2E04_W4]
    add eax, dword [edx + STATE_C2E10_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_943
.branch_93d:
    mov edx, dword [edx + STATE_C2E04_W4]
.branch_943:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C2DFC_W4
    add eax, 0x14
    mov ebx, 0x80
    call FUNCTION_1AAB6
    test eax, eax
    jl short .branch_96e
    mov eax, 0x4c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_96e:
    cmp dword [esp + 8], 0x14
    je short .branch_980
    cmp dword [esp + 8], 0x15
    jne near .branch_a82
.branch_980:
    movsx edi, word [esp]
    mov esi, edi
    shl esi, 5
    mov eax, STATE_C2DFC_W4
    add eax, esi
    add eax, 0x14
    call FUNCTION_1AA8A
    mov ebp, eax
    test eax, eax
    jl short .branch_9fb
    mov edx, dword [esi + STATE_C2E04_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1AB23
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    shl ebp, 2
    cmp edx, dword [ebp + STATE_8FAFC_W4]
    jne short .branch_9f0
    mov edx, dword [esi + STATE_C2E04_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1AB23
    shl eax, 5
    mov eax, dword [eax + STATE_C2E10_W4]
    mov dword [ebp + STATE_8FAFC_W4], eax
    jmp near .branch_a82
.branch_9f0:
    mov dword [ebp + STATE_8FAFC_W4], edx
    jmp near .branch_a82
.branch_9fb:
    mov edx, dword [esi + STATE_C2E10_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1AB23
    mov edx, eax
    cwde
    cmp eax, -1
    jne short .branch_a48
    cmp dword [esp + 8], 0x14
    jne short .branch_a2f
    mov edx, dword [esi + STATE_C2E10_W4]
    mov eax, edi
    mov ebx, 0xffffffff
    mov ecx, ebx
    jmp short .branch_a41
.branch_a2f:
    mov edx, dword [esi + STATE_C2E10_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, 0xffffffff
.branch_a41:
    call FUNCTION_1AB23
    mov edx, eax
.branch_a48:
    movsx edx, dx
    shl edx, 5
    mov edx, dword [edx + STATE_C2E10_W4]
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C2DFC_W4
    add eax, 0x14
    mov ebx, 0x80
    call FUNCTION_1AAB6
    test eax, eax
    jl short .branch_a82
    mov eax, 0x4e
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
.branch_a82:
    cmp dword [esp + 8], 9
    jne near .branch_d76
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_ad6
.branch_aa2:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    cmp edx, dword [esp + 0x24]
    je short .branch_abf
    mov eax, dword [eax + STATE_CAE00_W4]
    cmp eax, dword [esp + 0x28]
    jne short .branch_ad5
.branch_abf:
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_ad0
    mov word [esp + 4], cx
    jmp short .branch_ad5
.branch_ad0:
    mov word [esp + 6], cx
.branch_ad5:
    inc ecx
.branch_ad6:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_aa2
    xor ebp, ebp
.branch_ae1:
    movsx edx, word [nosplit esp + ebp*2 + 4]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_CADFC_W4]
    cmp ebx, dword [esp + 0x24]
    jne near .branch_c58
    mov eax, dword [eax + STATE_CAE00_W4]
    cmp eax, dword [esp + 0x28]
    jne near .branch_c58
    lea ecx, [edx - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_b1c
    movsx ecx, word [esp + 0x34]
.branch_b1c:
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0x1c], eax
    movsx edx, word [esp + eax + 4]
    shl edx, 5
    movsx eax, word [edx + STATE_CAE04_W4]
    shl eax, 5
    mov edi, ecx
    shl edi, 5
    mov ecx, dword [edi + STATE_CADFC_W4]
    add ecx, dword [eax + STATE_CADFC_W4]
    sar ecx, 1
    sub ecx, dword [edx + STATE_CADFC_W4]
    mov esi, dword [edi + STATE_CAE00_W4]
    add esi, dword [eax + STATE_CAE00_W4]
    sar esi, 1
    sub esi, dword [edx + STATE_CAE00_W4]
    mov ebx, STATE_CADFC_W4
    add ebx, edi
    mov dword [esp + 0x14], ebx
    mov ebx, STATE_CADFC_W4
    add ebx, edx
    test ecx, ecx
    je short .branch_be1
    movsx ecx, word [eax + STATE_CAE04_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CADFC_W4]
    sub ecx, dword [eax + STATE_CADFC_W4]
    mov edx, dword [edx + STATE_CADFC_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_1AAB6
    mov edx, dword [edi + STATE_CADFC_W4]
    add edx, ecx
    mov eax, dword [esp + 0x14]
    mov ebx, 4
    call FUNCTION_1AAB6
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    add edx, ecx
    add eax, strict dword STATE_CADFC_W4
    jmp near .branch_d54
.branch_be1:
    test esi, esi
    je near .branch_d5e
    movsx esi, word [eax + STATE_CAE04_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CAE00_W4]
    sub esi, dword [eax + STATE_CAE00_W4]
    mov edx, dword [edx + STATE_CAE00_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_1AAB6
    mov edx, dword [edi + STATE_CAE00_W4]
    add edx, esi
    mov eax, dword [esp + 0x14]
    add eax, 4
    mov ebx, 4
    call FUNCTION_1AAB6
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    add edx, esi
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    jmp near .branch_d54
.branch_c58:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_c6c
    movsx ecx, word [esp + 0x34]
.branch_c6c:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx esi, word [eax + STATE_CAE04_W4]
    shl esi, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CADFC_W4]
    add ecx, dword [esi + STATE_CADFC_W4]
    sar ecx, 1
    sub ecx, dword [eax + STATE_CADFC_W4]
    mov ebx, dword [edx + STATE_CAE00_W4]
    mov dword [esp + 0x2c], ebx
    mov ebx, dword [esi + STATE_CAE00_W4]
    add dword [esp + 0x2c], ebx
    mov esi, dword [esp + 0x2c]
    sar esi, 1
    sub esi, dword [eax + STATE_CAE00_W4]
    mov ebx, STATE_CADFC_W4
    add ebx, edx
    mov dword [esp + 0x10], ebx
    add eax, strict dword STATE_CADFC_W4
    test ecx, ecx
    je short .branch_d0c
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1AAB6
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x10]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    mov edx, ecx
    jmp short .branch_d54
.branch_d0c:
    test esi, esi
    je short .branch_d5e
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1AAB6
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x10]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    mov edx, esi
.branch_d54:
    mov ebx, 4
    call FUNCTION_1AAB6
.branch_d5e:
    inc ebp
    cmp ebp, 2
    jl near .branch_ae1
    mov eax, 0x4a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_d76:
    cmp dword [esp + 8], 0xd
    jne near .branch_df2
    xor ecx, ecx
    jmp short .branch_de7
.branch_d85:
    lea eax, [ecx + ecx]
    mov dx, word [eax + STATE_3D84_W2]
    cmp dx, word [esp]
    jne short .branch_de6
    cmp word [eax + STATE_392C_W2], 0
    jne short .branch_dd6
    mov dx, word [eax + STATE_38AC_W2]
    cmp dx, word [eax + STATE_3B0C_W2]
    jne short .branch_dcd
    mov dx, word [eax + STATE_395C_W2]
    mov word [eax + STATE_392C_W2], dx
    mov eax, 0x16
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    jmp short .branch_de6
.branch_dcd:
    mov dx, word [eax + STATE_395C_W2]
    jmp short .branch_ddd
.branch_dd6:
    mov dx, word [eax + STATE_392C_W2]
.branch_ddd:
    neg edx
    mov word [eax + STATE_392C_W2], dx
.branch_de6:
    inc ecx
.branch_de7:
    movsx eax, word [STATE_8A70_W2]
    cmp ecx, eax
    jl short .branch_d85
.branch_df2:
    cmp dword [esp + 8], 0x10
    jne near .branch_11b2
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_e37
.branch_e12:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CAE18_W4], 6
    jne short .branch_e36
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_e31
    mov word [esp + 4], cx
    jmp short .branch_e36
.branch_e31:
    mov word [esp + 6], cx
.branch_e36:
    inc ecx
.branch_e37:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_e12
    xor ebp, ebp
.branch_e42:
    movsx esi, word [nosplit esp + ebp*2 + 4]
    mov eax, esi
    shl eax, 5
    movsx edx, word [eax + STATE_CAE04_W4]
    shl edx, 5
    mov ecx, dword [eax + STATE_CADFC_W4]
    add ecx, dword [edx + STATE_CADFC_W4]
    sar ecx, 1
    cmp ecx, dword [esp + 0x24]
    jne near .branch_1052
    mov eax, dword [eax + STATE_CAE00_W4]
    add eax, dword [edx + STATE_CAE00_W4]
    sar eax, 1
    cmp eax, dword [esp + 0x28]
    jne near .branch_1052
    lea ecx, [esi - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_e97
    movsx ecx, word [esp + 0x34]
.branch_e97:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    shl ecx, 5
    mov dword [esp + 0x20], ecx
    mov ecx, dword [ecx + STATE_CADFC_W4]
    sub ecx, dword [eax + STATE_CADFC_W4]
    mov esi, dword [esp + 0x20]
    mov esi, dword [esi + STATE_CAE00_W4]
    sub esi, dword [eax + STATE_CAE00_W4]
    mov edx, STATE_CADFC_W4
    add edx, dword [esp + 0x20]
    mov dword [esp + 0xc], edx
    mov ebx, STATE_CADFC_W4
    add ebx, eax
    test ecx, ecx
    je near .branch_f91
    movsx edx, word [eax + STATE_CAE04_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CAE04_W4]
    shl edx, 5
    movsx ecx, word [edx + STATE_CAE04_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CADFC_W4]
    sub ecx, dword [edx + STATE_CADFC_W4]
    mov edx, dword [eax + STATE_CADFC_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_1AAB6
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CADFC_W4]
    add edx, ecx
    mov eax, dword [esp + 0xc]
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    add edx, ecx
    add eax, strict dword STATE_CADFC_W4
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CADFC_W4]
    add edx, ecx
    add eax, strict dword STATE_CADFC_W4
    jmp near .branch_1190
.branch_f91:
    test esi, esi
    je near .branch_119a
    movsx edx, word [eax + STATE_CAE04_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CAE04_W4]
    shl edx, 5
    movsx esi, word [edx + STATE_CAE04_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CAE00_W4]
    sub esi, dword [edx + STATE_CAE00_W4]
    mov edx, dword [eax + STATE_CAE00_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_1AAB6
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CAE00_W4]
    add edx, esi
    mov eax, dword [esp + 0xc]
    add eax, 4
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    add edx, esi
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CAE00_W4]
    add edx, esi
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    jmp near .branch_1190
.branch_1052:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_1066
    movsx ecx, word [esp + 0x34]
.branch_1066:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CADFC_W4]
    sub ecx, dword [eax + STATE_CADFC_W4]
    mov esi, dword [edx + STATE_CAE00_W4]
    sub esi, dword [eax + STATE_CAE00_W4]
    mov ebx, STATE_CADFC_W4
    add ebx, edx
    mov dword [esp + 0x18], ebx
    add eax, strict dword STATE_CADFC_W4
    test ecx, ecx
    je short .branch_1112
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1AAB6
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x18]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    mov edx, ecx
    jmp near .branch_1190
.branch_1112:
    test esi, esi
    je near .branch_119a
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1AAB6
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x18]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1AAB6
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CAE04_W4]
    shl eax, 5
    add eax, strict dword STATE_CADFC_W4
    add eax, 4
    mov edx, esi
.branch_1190:
    mov ebx, 4
    call FUNCTION_1AAB6
.branch_119a:
    inc ebp
    cmp ebp, 2
    jl near .branch_e42
    mov eax, 0x17
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
.branch_11b2:
    add esp, 0x38
    jmp near FUNCTION_BAFE
    push ebx
    push ecx
    push edx
    push esi
    movsx edx, ax
    mov eax, edx
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov ebx, dword [eax + STATE_9AE1C_W4]
    and ebx, strict dword 0xffff
    cmp ebx, 2
    jne short .branch_120f
    push 9
    movsx ebx, word [eax + STATE_9AE18_W4]
    push ebx
    push 0x64
    movsx ebx, word [eax + STATE_9AE0E_W4]
    push ebx
    mov esi, dword [eax + STATE_9AE04_W4]
    mov ecx, dword [eax + STATE_9AE00_W4]
    mov ebx, dword [eax + STATE_9ADFC_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, ecx
    mov ecx, esi
    call FUNCTION_3FF4
.branch_120f:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    mov ebx, eax
    cmp word [STATE_1828_W2], 5
    jne short .branch_1232
    cwde
    mov word [nosplit eax*2 + STATE_87DC_W2], 0xa0
    xor eax, eax
    pop ecx
    pop ebx
    ret
.branch_1232:
    test dx, dx
    jle short .branch_126b
    cwde
    add eax, eax
    cmp word [eax + STATE_87DC_W2], strict word 0xa0
    jge short .branch_1267
    add word [eax + STATE_87DC_W2], dx
    cmp word [eax + STATE_87DC_W2], strict word 0xa0
    jle short .branch_1260
    mov word [eax + STATE_87DC_W2], 0xa0
.branch_1260:
    mov ecx, 1
    jmp short .branch_12b0
.branch_1267:
    xor ecx, ecx
    jmp short .branch_12b0
.branch_126b:
    mov ax, word [STATE_16C3_W2]
    cmp ax, strict word 1
    jb short .branch_129b
    jbe short .branch_1281
    cmp ax, strict word 3
    je short .branch_128d
    jmp short .branch_129b
.branch_1281:
    movsx eax, dx
    call FUNCTION_253F2
    sar eax, 1
    jmp short .branch_12a3
.branch_128d:
    movsx eax, dx
    call FUNCTION_253F2
    mov edx, eax
    add edx, eax
    jmp short .branch_12a5
.branch_129b:
    movsx eax, dx
    call FUNCTION_253F2
.branch_12a3:
    mov edx, eax
.branch_12a5:
    movsx eax, bx
    sub word [nosplit eax*2 + STATE_87DC_W2], dx
.branch_12b0:
    movsx eax, bx
    add eax, eax
    cmp word [eax + STATE_87DC_W2], 0
    jg short .branch_12f4
    mov edx, dword [STATE_8808_W2]
    mov dword [STATE_87B8_W2], edx
    mov word [eax + STATE_87DC_W2], 0
    call FUNCTION_253BE
    test al, 1
    je short .branch_12e4
    mov eax, 9
    jmp short .branch_12e9
.branch_12e4:
    mov eax, 0xa
.branch_12e9:
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_58A
    jmp short .branch_133e
.branch_12f4:
    cmp word [eax + STATE_87DC_W2], 8
    jge short .branch_1318
    mov byte [STATE_EC5E5_W4], 9
.branch_1305:
    mov eax, 0x58
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_58A
    jmp short .branch_1345
.branch_1318:
    cmp word [eax + STATE_87DC_W2], 0x12
    jge short .branch_132b
    mov byte [STATE_EC5E5_W4], 0xb
    jmp short .branch_1305
.branch_132b:
    cmp word [eax + STATE_87DC_W2], 0x19
    jge short .branch_133e
    mov byte [STATE_EC5E5_W4], 0xd
    jmp short .branch_1305
.branch_133e:
    mov byte [STATE_EC5E5_W4], 0xf
.branch_1345:
    movsx eax, cx
    pop ecx
    pop ebx
    ret
    mov eax, edx
    cmp word [STATE_1828_W2], 5
    jne short .branch_1367
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_16F7_W2], 0xa0
    xor eax, eax
    ret
.branch_1367:
    test bx, bx
    jle short .branch_139d
    movsx eax, dx
    add eax, eax
    cmp word [eax + STATE_16F7_W2], strict word 0xa0
    jge short .branch_13bc
    add word [eax + STATE_16F7_W2], bx
    cmp word [eax + STATE_16F7_W2], strict word 0xa0
    jle short .branch_1397
    mov word [eax + STATE_16F7_W2], 0xa0
.branch_1397:
    mov eax, 1
    ret
.branch_139d:
    movsx eax, dx
    add eax, eax
    add word [eax + STATE_16F7_W2], bx
    cmp word [eax + STATE_16F7_W2], 0
    jge short .branch_13bc
    mov word [eax + STATE_16F7_W2], 0
.branch_13bc:
    xor eax, eax
    ret
    cmp word [STATE_1828_W2], 5
    jne short .branch_13d7
    cwde
    mov word [nosplit eax*2 + STATE_87E0_W2], 0xa0
    xor eax, eax
    ret
.branch_13d7:
    test dx, dx
    jle short .branch_140b
    cwde
    add eax, eax
    cmp word [eax + STATE_87E0_W2], strict word 0xa0
    jge short .branch_1428
    add word [eax + STATE_87E0_W2], dx
    cmp word [eax + STATE_87E0_W2], strict word 0xa0
    jle short .branch_1405
    mov word [eax + STATE_87E0_W2], 0xa0
.branch_1405:
    mov eax, 1
    ret
.branch_140b:
    cwde
    add eax, eax
    add word [eax + STATE_87E0_W2], dx
    cmp word [eax + STATE_87E0_W2], 0
    jge short .branch_1428
    mov word [eax + STATE_87E0_W2], 0
.branch_1428:
    xor eax, eax
    ret
%elif EDITION == 1
.branch_0:
    cmp ax, strict word 4
    je short .branch_38
    jmp near .branch_10d
.branch_b:
    test ax, ax
    jbe short .branch_1b
    cmp ax, strict word 1
    je short .branch_2c
    jmp near .branch_10d
.branch_1b:
    xor eax, eax
    call FUNCTION_6BA6
    call FUNCTION_6784
    jmp near .branch_10d
.branch_2c:
    xor eax, eax
    call FUNCTION_60A4
    jmp near .branch_10d
.branch_38:
    xor eax, eax
    call FUNCTION_6582
    jmp near .branch_10d
.branch_44:
    mov word [STATE_16DF_W2], 0
    mov dword [STATE_8D4C_W2], 0
    mov dword [STATE_8D44_W2], 0
    mov dword [STATE_70AC_W2], 0
    mov word [STATE_17C8_W2], 0
    mov word [STATE_17CA_W2], 0
    mov word [STATE_17CC_W2], 0
    mov word [STATE_17CE_W2], 0
    mov word [STATE_17D0_W2], 0
    mov word [STATE_17D2_W2], 0
    mov word [STATE_17C2_W2], 0
    mov word [STATE_16C9_W2], 0
    mov word [STATE_17AC_W2], 1
    mov dword [STATE_17AE_W2], 1
    mov dword [STATE_17B2_W2], 1
    mov dword [STATE_17B6_W2], 1
    mov dword [STATE_17BA_W2], 0x11
    mov dword [STATE_17BE_W2], 2
    mov word [STATE_16C3_W2], 0
    mov eax, 0x3e8
    call FUNCTION_770B
    jmp near FUNCTION_DF3
.branch_106:
    xor eax, eax
    call FUNCTION_6314
.branch_10d:
    cmp word [STATE_16C3_W2], 0
    jne near .branch_186
    cmp word [STATE_16DF_W2], 9
    je short .branch_186
    cmp byte [STATE_9B3D8_W4], 0
    jne short .branch_186
    movsx eax, word [STATE_ECC4E_W4]
    movsx eax, word [nosplit eax*2 + STATE_8DC4_W2]
    shl eax, 5
    cmp dword [eax + STATE_C34B0_W4], strict dword 0xffff
    je short .branch_186
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_5B87
    mov ax, word [STATE_16DF_W2]
    cmp ax, strict word 3
    jb near .branch_b
    jbe near .branch_44
    cmp ax, strict word 8
    jb near .branch_0
    jbe short .branch_106
    cmp ax, strict word 9
    je near .branch_24d
    jmp short .branch_10d
.branch_186:
    mov byte [STATE_9B395_W4], 0
    movzx ecx, byte [STATE_929F_W2]
    mov eax, 0x2f8
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [STATE_8D44_W2], eax
.branch_1a5:
    cmp word [STATE_16C3_W2], 1
    jne near .branch_24d
    cmp dword [STATE_8D44_W2], 0
    jl near .branch_24d
    cmp dword [STATE_17B2_W2], 0
    je short .branch_1e5
    mov eax, dword [STATE_8EA0_W2]
    sub eax, dword [STATE_8E54_W2]
    cmp eax, 0x78
    jle short .branch_228
    mov dword [STATE_17B2_W2], 0
    jmp short .branch_228
.branch_1e5:
    mov eax, dword [STATE_8D44_W2]
    dec dword [STATE_8D44_W2]
    mov ax, word [STATE_8DA0_W2]
    add eax, strict dword 0x10
    and ah, 7
    mov word [STATE_8DA0_W2], ax
    mov eax, dword [STATE_8D58_W2]
    shl eax, 5
    mov edx, dword [eax + STATE_C34A8_W4]
    sub edx, strict dword 0x1e00
    mov dword [STATE_4FBC_W2], edx
    add dword [eax + STATE_C34A8_W4], strict dword 0x200
.branch_228:
    mov eax, dword [STATE_8D60_W2]
    shl eax, 5
    mov byte [eax + STATE_CB49F_W4], 0xf6
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_5B87
    call FUNCTION_6784
    jmp near .branch_1a5
.branch_24d:
    cmp word [STATE_16E1_W2], 3
    jne near .branch_2e3
    cmp word [STATE_16C3_W2], 9
    jne near .branch_2e3
    call FUNCTION_1CA3C
    mov word [STATE_16D7_W2], 0xffff
    mov eax, 0xe
    mov edx, 1
    mov ebx, 0x64
    call FUNCTION_76C0
    mov eax, 0x13
    int 0x10
    mov eax, STATE_2DE_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_1B3E3
    mov eax, 0x85
    call FUNCTION_1D1
.branch_2ad:
    cmp byte [STATE_9B395_W4], 0
    jne short .branch_2e3
    cmp byte [STATE_9B3B0_W4], 0
    jne short .branch_2e3
    cmp byte [STATE_9B430_W4], 0
    jne short .branch_2e3
    cmp byte [STATE_9B3CD_W4], 0
    jne short .branch_2e3
    cmp byte [STATE_9B3CC_W4], 0
    jne short .branch_2e3
    cmp byte [STATE_9B3B1_W4], 0
    je short .branch_2ad
.branch_2e3:
    xor eax, eax
.branch_2e5:
    inc eax
    cmp eax, strict dword 0x10000
    jl short .branch_2e5
    cmp word [STATE_15EE_W2], 0
    je short .branch_311
    xor eax, eax
    mov edx, 0x7d0
    call FUNCTION_1CCF8
.branch_303:
    call FUNCTION_1CDC0
    test eax, eax
    jne short .branch_303
    call FUNCTION_1CA3C
.branch_311:
    xor eax, eax
    xor edx, edx
    call FUNCTION_83CB
    call FUNCTION_52A
    call FUNCTION_E0BC
    cmp word [esp + 0x14], 2
    je short .branch_333
    mov eax, 3
    int 0x10
.branch_333:
    mov eax, dword [STATE_90F0_W2]
    call FUNCTION_1D5C4
    mov eax, dword [STATE_90F4_W2]
    call FUNCTION_1D5C4
    mov eax, STATE_2EF_W2
    mov edx, STATE_2EB_W2
    call FUNCTION_1D3E3
    mov esi, eax
    mov ebp, eax
    test eax, eax
    je near .branch_4ad
    mov eax, STATE_8DD4_W2
    mov edx, 0x17
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_9140_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_9167_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_918E_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_91B5_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_91DC_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_9203_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_922A_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_9251_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov eax, STATE_9278_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6F8
    mov al, byte [STATE_17BA_W2]
    mov byte [STATE_16D9_W2], al
    mov al, byte [STATE_17BE_W2]
    mov byte [STATE_16DA_W2], al
    cmp word [STATE_16E7_W2], 0
    je short .branch_46f
    mov byte [STATE_16DD_W2], 8
    mov al, byte [STATE_16E3_W2]
    mov byte [STATE_16DE_W2], al
    jmp short .branch_490
.branch_46f:
    cmp word [STATE_16DF_W2], 9
    jne short .branch_482
    mov byte [STATE_16DD_W2], 9
    jmp short .branch_489
.branch_482:
    mov byte [STATE_16DD_W2], 1
.branch_489:
    mov byte [STATE_16DE_W2], 0
.branch_490:
    mov eax, STATE_16D9_W2
    mov edx, 6
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_1D6F8
    mov eax, ebp
    call FUNCTION_1D5C4
.branch_4ad:
    xor eax, eax
    add esp, 0x18
    pop ebp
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
    sub esp, 0x34
    push eax
    cwde
    shl eax, 5
    mov edx, dword [eax + STATE_C34B0_W4]
    and edx, strict dword 0xffff
    mov dword [esp + 8], edx
    mov dx, word [eax + STATE_C3494_W4]
    mov dword [esp + 0x30], edx
    add dx, word [eax + STATE_C3496_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x34], eax
    mov dword [esp + 0x24], 0
    mov dword [esp + 0x28], 0
    movsx ecx, word [esp + 0x30]
    jmp short .branch_520
.branch_506:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    add dword [esp + 0x24], edx
    mov eax, dword [eax + STATE_CB498_W4]
    add dword [esp + 0x28], eax
    inc ecx
.branch_520:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_506
    movsx edx, word [esp + 0x30]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 0x24]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x24], eax
    mov eax, dword [esp + 0x28]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x28], eax
    cmp dword [esp + 8], 6
    je short .branch_563
    cmp dword [esp + 8], 8
    jne near .branch_661
.branch_563:
    movsx edx, word [esp]
    mov ebx, edx
    shl ebx, 5
    mov eax, STATE_C3494_W4
    add eax, ebx
    add eax, 8
    call FUNCTION_12D8B
    mov ecx, eax
    test eax, eax
    jl short .branch_5eb
    cmp dword [esp + 8], 8
    jne short .branch_59a
    mov eax, dword [ebx + STATE_C349C_W4]
    add eax, dword [ebx + STATE_C34A8_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_5a0
.branch_59a:
    mov ebx, dword [ebx + STATE_C34A8_W4]
.branch_5a0:
    mov esi, ecx
    shl esi, 2
    cmp ebx, dword [esi + STATE_90194_W4]
    jne short .branch_5e0
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C34A8_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_12E24
    shl eax, 5
    mov eax, dword [eax + STATE_C349C_W4]
    mov dword [esi + STATE_90194_W4], eax
    jmp near .branch_661
.branch_5e0:
    mov dword [esi + STATE_90194_W4], ebx
    jmp near .branch_661
.branch_5eb:
    mov eax, dword [ebx + STATE_C349C_W4]
    cmp eax, dword [ebx + STATE_C34A8_W4]
    jne short .branch_618
    mov ebx, eax
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_12E24
    mov ebx, eax
    shl ebx, 5
    mov ebx, dword [ebx + STATE_C349C_W4]
    jmp short .branch_631
.branch_618:
    cmp dword [esp + 8], 8
    jne short .branch_62b
    add eax, dword [ebx + STATE_C34A8_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_631
.branch_62b:
    mov ebx, dword [ebx + STATE_C34A8_W4]
.branch_631:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C3494_W4
    add eax, 8
    mov edx, ebx
    mov ebx, 0x80
    call FUNCTION_12DB7
    test eax, eax
    jl short .branch_661
    mov eax, 0x4a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_661:
    cmp dword [esp + 8], 7
    je short .branch_673
    cmp dword [esp + 8], 8
    jne near .branch_773
.branch_673:
    movsx edx, word [esp]
    mov ebx, edx
    shl ebx, 5
    mov eax, STATE_C3494_W4
    add eax, ebx
    add eax, 0x14
    call FUNCTION_12D8B
    mov ecx, eax
    test eax, eax
    jl short .branch_6f7
    cmp dword [esp + 8], 8
    jne short .branch_6aa
    mov eax, dword [ebx + STATE_C349C_W4]
    add eax, dword [ebx + STATE_C34A8_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_6b0
.branch_6aa:
    mov ebx, dword [ebx + STATE_C349C_W4]
.branch_6b0:
    mov esi, ecx
    shl esi, 2
    cmp ebx, dword [esi + STATE_90194_W4]
    jne short .branch_6ec
    movsx eax, word [esp]
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C349C_W4]
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_12E24
    shl eax, 5
    mov eax, dword [eax + STATE_C34A8_W4]
    mov dword [esi + STATE_90194_W4], eax
    jmp near .branch_773
.branch_6ec:
    mov dword [esi + STATE_90194_W4], ebx
    jmp near .branch_773
.branch_6f7:
    mov eax, dword [ebx + STATE_C34A8_W4]
    cmp eax, dword [ebx + STATE_C349C_W4]
    jne short .branch_724
    mov ebx, eax
    mov eax, edx
    mov edx, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_12E24
    mov ebx, eax
    shl ebx, 5
    mov ebx, dword [ebx + STATE_C34A8_W4]
    jmp short .branch_743
.branch_724:
    cmp dword [esp + 8], 8
    jne short .branch_73d
    mov eax, dword [ebx + STATE_C349C_W4]
    add eax, dword [ebx + STATE_C34A8_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_743
.branch_73d:
    mov ebx, dword [ebx + STATE_C349C_W4]
.branch_743:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C3494_W4
    add eax, 0x14
    mov edx, ebx
    mov ebx, 0x80
    call FUNCTION_12DB7
    test eax, eax
    jl short .branch_773
    mov eax, 0x4c
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_773:
    cmp dword [esp + 8], 9
    jne near .branch_a6a
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_7c7
.branch_793:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    cmp edx, dword [esp + 0x24]
    je short .branch_7b0
    mov eax, dword [eax + STATE_CB498_W4]
    cmp eax, dword [esp + 0x28]
    jne short .branch_7c6
.branch_7b0:
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_7c1
    mov word [esp + 4], cx
    jmp short .branch_7c6
.branch_7c1:
    mov word [esp + 6], cx
.branch_7c6:
    inc ecx
.branch_7c7:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_793
    xor ebp, ebp
.branch_7d2:
    movsx edx, word [nosplit esp + ebp*2 + 4]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_CB494_W4]
    cmp ebx, dword [esp + 0x24]
    jne near .branch_949
    mov eax, dword [eax + STATE_CB498_W4]
    cmp eax, dword [esp + 0x28]
    jne near .branch_949
    lea ecx, [edx - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_80d
    movsx ecx, word [esp + 0x34]
.branch_80d:
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0x1c], eax
    movsx edx, word [esp + eax + 4]
    shl edx, 5
    movsx eax, word [edx + STATE_CB49C_W4]
    shl eax, 5
    mov edi, ecx
    shl edi, 5
    mov ecx, dword [edi + STATE_CB494_W4]
    add ecx, dword [eax + STATE_CB494_W4]
    sar ecx, 1
    sub ecx, dword [edx + STATE_CB494_W4]
    mov esi, dword [edi + STATE_CB498_W4]
    add esi, dword [eax + STATE_CB498_W4]
    sar esi, 1
    sub esi, dword [edx + STATE_CB498_W4]
    mov ebx, STATE_CB494_W4
    add ebx, edi
    mov dword [esp + 0xc], ebx
    mov ebx, STATE_CB494_W4
    add ebx, edx
    test ecx, ecx
    je short .branch_8d2
    movsx ecx, word [eax + STATE_CB49C_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CB494_W4]
    sub ecx, dword [eax + STATE_CB494_W4]
    mov edx, dword [edx + STATE_CB494_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_12DB7
    mov edx, dword [edi + STATE_CB494_W4]
    add edx, ecx
    mov eax, dword [esp + 0xc]
    mov ebx, 4
    call FUNCTION_12DB7
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    add edx, ecx
    add eax, strict dword STATE_CB494_W4
    jmp near .branch_a45
.branch_8d2:
    test esi, esi
    je near .branch_a4f
    movsx esi, word [eax + STATE_CB49C_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CB498_W4]
    sub esi, dword [eax + STATE_CB498_W4]
    mov edx, dword [edx + STATE_CB498_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_12DB7
    mov edx, dword [edi + STATE_CB498_W4]
    add edx, esi
    mov eax, dword [esp + 0xc]
    add eax, 4
    mov ebx, 4
    call FUNCTION_12DB7
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    add edx, esi
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    jmp near .branch_a45
.branch_949:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_95d
    movsx ecx, word [esp + 0x34]
.branch_95d:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx esi, word [eax + STATE_CB49C_W4]
    shl esi, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CB494_W4]
    add ecx, dword [esi + STATE_CB494_W4]
    sar ecx, 1
    sub ecx, dword [eax + STATE_CB494_W4]
    mov ebx, dword [edx + STATE_CB498_W4]
    mov dword [esp + 0x2c], ebx
    mov ebx, dword [esi + STATE_CB498_W4]
    add dword [esp + 0x2c], ebx
    mov esi, dword [esp + 0x2c]
    sar esi, 1
    sub esi, dword [eax + STATE_CB498_W4]
    mov ebx, STATE_CB494_W4
    add ebx, edx
    mov dword [esp + 0x14], ebx
    add eax, strict dword STATE_CB494_W4
    test ecx, ecx
    je short .branch_9fd
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12DB7
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x14]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    mov edx, ecx
    jmp short .branch_a45
.branch_9fd:
    test esi, esi
    je short .branch_a4f
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12DB7
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x14]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    mov edx, esi
.branch_a45:
    mov ebx, 4
    call FUNCTION_12DB7
.branch_a4f:
    inc ebp
    cmp ebp, 2
    jl near .branch_7d2
    mov eax, 0x4a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_a6a:
    cmp dword [esp + 8], 0xd
    jne near .branch_ae9
    xor ecx, ecx
    jmp short .branch_ade
.branch_a79:
    lea eax, [ecx + ecx]
    mov dx, word [eax + STATE_4194_W2]
    cmp dx, word [esp]
    jne short .branch_add
    cmp word [eax + STATE_3954_W2], 0
    jne short .branch_acd
    mov dx, word [eax + STATE_38C4_W2]
    cmp dx, word [eax + STATE_3A94_W2]
    jne short .branch_ac4
    mov dx, word [eax + STATE_3994_W2]
    mov word [eax + STATE_3954_W2], dx
    mov eax, 0x16
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
    jmp short .branch_add
.branch_ac4:
    mov dx, word [eax + STATE_3994_W2]
    jmp short .branch_ad4
.branch_acd:
    mov dx, word [eax + STATE_3954_W2]
.branch_ad4:
    neg edx
    mov word [eax + STATE_3954_W2], dx
.branch_add:
    inc ecx
.branch_ade:
    movsx eax, word [STATE_9108_W2]
    cmp ecx, eax
    jl short .branch_a79
.branch_ae9:
    cmp dword [esp + 8], 0x10
    jne near .branch_e9d
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_b2e
.branch_b09:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CB4B0_W4], 6
    jne short .branch_b2d
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_b28
    mov word [esp + 4], cx
    jmp short .branch_b2d
.branch_b28:
    mov word [esp + 6], cx
.branch_b2d:
    inc ecx
.branch_b2e:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_b09
    xor ebp, ebp
.branch_b39:
    movsx esi, word [nosplit esp + ebp*2 + 4]
    mov eax, esi
    shl eax, 5
    movsx edx, word [eax + STATE_CB49C_W4]
    shl edx, 5
    mov ebx, dword [eax + STATE_CB494_W4]
    add ebx, dword [edx + STATE_CB494_W4]
    sar ebx, 1
    cmp ebx, dword [esp + 0x24]
    jne near .branch_d49
    mov eax, dword [eax + STATE_CB498_W4]
    add eax, dword [edx + STATE_CB498_W4]
    sar eax, 1
    cmp eax, dword [esp + 0x28]
    jne near .branch_d49
    lea ecx, [esi - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_b8e
    movsx ecx, word [esp + 0x34]
.branch_b8e:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    shl ecx, 5
    mov dword [esp + 0x20], ecx
    mov ecx, dword [ecx + STATE_CB494_W4]
    sub ecx, dword [eax + STATE_CB494_W4]
    mov esi, dword [esp + 0x20]
    mov esi, dword [esi + STATE_CB498_W4]
    sub esi, dword [eax + STATE_CB498_W4]
    mov edx, STATE_CB494_W4
    add edx, dword [esp + 0x20]
    mov dword [esp + 0x10], edx
    mov ebx, STATE_CB494_W4
    add ebx, eax
    test ecx, ecx
    je near .branch_c88
    movsx edx, word [eax + STATE_CB49C_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CB49C_W4]
    shl edx, 5
    movsx ecx, word [edx + STATE_CB49C_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CB494_W4]
    sub ecx, dword [edx + STATE_CB494_W4]
    mov edx, dword [eax + STATE_CB494_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_12DB7
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CB494_W4]
    add edx, ecx
    mov eax, dword [esp + 0x10]
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    add edx, ecx
    add eax, strict dword STATE_CB494_W4
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB494_W4]
    add edx, ecx
    add eax, strict dword STATE_CB494_W4
    jmp near .branch_e89
.branch_c88:
    test esi, esi
    je near .branch_e93
    movsx edx, word [eax + STATE_CB49C_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CB49C_W4]
    shl edx, 5
    movsx esi, word [edx + STATE_CB49C_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CB498_W4]
    sub esi, dword [edx + STATE_CB498_W4]
    mov edx, dword [eax + STATE_CB498_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_12DB7
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CB498_W4]
    add edx, esi
    mov eax, dword [esp + 0x10]
    add eax, 4
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    add edx, esi
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CB498_W4]
    add edx, esi
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    jmp near .branch_e89
.branch_d49:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_d5d
    movsx ecx, word [esp + 0x34]
.branch_d5d:
    lea edi, [byte ebp + ebp + 0]
    movsx edx, word [esp + edi + 4]
    shl edx, 5
    mov eax, ecx
    shl eax, 5
    mov ecx, dword [eax + STATE_CB494_W4]
    sub ecx, dword [edx + STATE_CB494_W4]
    mov esi, dword [eax + STATE_CB498_W4]
    sub esi, dword [edx + STATE_CB498_W4]
    mov ebx, STATE_CB494_W4
    add ebx, eax
    mov dword [esp + 0x18], ebx
    mov eax, STATE_CB494_W4
    add eax, edx
    test ecx, ecx
    je short .branch_e0b
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12DB7
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x18]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    mov edx, ecx
    jmp near .branch_e89
.branch_e0b:
    test esi, esi
    je near .branch_e93
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12DB7
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x18]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12DB7
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CB49C_W4]
    shl eax, 5
    add eax, strict dword STATE_CB494_W4
    add eax, 4
    mov edx, esi
.branch_e89:
    mov ebx, 4
    call FUNCTION_12DB7
.branch_e93:
    inc ebp
    cmp ebp, 2
    jl near .branch_b39
.branch_e9d:
    add esp, 0x38
    jmp near FUNCTION_657B
    push ebx
    push edx
    movsx edx, ax
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov eax, dword [eax*8 + STATE_9B4B4_W4]
    and eax, strict dword 0xffff
    cmp eax, 0xa
    jne short .branch_ed0
    mov eax, 0x5e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_582
.branch_ed0:
    pop edx
    pop ebx
    ret
%elif EDITION == 2
.branch_0:
    cmp word [STATE_151D_W2], 0
    jne near .branch_cd
    cmp word [STATE_1531_W2], 9
    je near .branch_cd
    movsx eax, word [STATE_EECCA_W4]
    movsx eax, word [nosplit eax*2 + STATE_AE34_W2]
    shl eax, 5
    cmp dword [eax + STATE_C552C_W4], strict dword 0xffff
    je near .branch_cd
    cmp word [STATE_EECCC_W4], 1
    jg short .branch_0
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_ACEC
    mov ax, word [STATE_1531_W2]
    cmp ax, strict word 4
    jb short .branch_7e
    jbe short .branch_b5
    cmp ax, strict word 8
    jb short .branch_76
    jbe short .branch_c1
    cmp ax, strict word 9
    je near .branch_1cb
    jmp short .branch_0
.branch_76:
    cmp ax, strict word 6
    je short .branch_b5
    jmp short .branch_0
.branch_7e:
    test ax, ax
    jbe short .branch_8e
    cmp ax, strict word 1
    je short .branch_a9
    jmp near .branch_0
.branch_8e:
    cmp word [STATE_AEEC_W2], 0
    jle short .branch_9f
    xor eax, eax
    call FUNCTION_C3C6
.branch_9f:
    call FUNCTION_C2F9
    jmp near .branch_0
.branch_a9:
    xor eax, eax
    call FUNCTION_B430
    jmp near .branch_0
.branch_b5:
    xor eax, eax
    call FUNCTION_B985
    jmp near .branch_0
.branch_c1:
    xor eax, eax
    call FUNCTION_B6B8
    jmp near .branch_0
.branch_cd:
    cmp word [STATE_151D_W2], 0
    jle short .branch_123
    cmp word [STATE_151D_W2], 4
    jge short .branch_123
    call .branch_412
    mov dword [STATE_3342_W2], 0
    call .branch_676
    test eax, eax
    je near .branch_181
    call FUNCTION_245CC
    mov word [STATE_1529_W2], 0xffff
    mov word [STATE_1533_W2], 4
    mov dword [STATE_3342_W2], 1
    jmp near .branch_1e3
.branch_123:
    cmp word [STATE_151D_W2], 7
    jne short .branch_181
    mov ax, word [STATE_15F8_W2]
    mov word [STATE_151F_W2], ax
    mov ax, word [STATE_15F2_W2]
    mov word [STATE_1521_W2], ax
    mov ax, word [STATE_15F4_W2]
    mov word [STATE_1523_W2], ax
    mov ax, word [STATE_15F6_W2]
    mov word [STATE_1525_W2], ax
    mov word [STATE_151D_W2], 0
    mov word [STATE_15F2_W2], 0
    mov word [STATE_15F4_W2], 0
    mov word [STATE_15F6_W2], 0
.branch_181:
    cmp word [STATE_1531_W2], 9
    je short .branch_1cb
    mov eax, 0x7d0
    call FUNCTION_F2AF
    mov eax, STATE_6D94_W2
    call FUNCTION_2522
    call FUNCTION_CEFA
    call FUNCTION_168A5
    mov dword [STATE_AF10_W2], 0
    mov word [STATE_1529_W2], 0xffff
    mov dword [STATE_AEA4_W2], 0
    jmp near FUNCTION_D9C
.branch_1cb:
    cmp word [STATE_1533_W2], 4
    jne short .branch_1e3
    call FUNCTION_245CC
    mov word [STATE_1529_W2], 0xffff
.branch_1e3:
    xor eax, eax
.branch_1e5:
    inc eax
    cmp eax, strict dword 0x10000
    jl short .branch_1e5
    cmp word [STATE_143E_W2], 0
    je short .branch_211
    xor eax, eax
    mov edx, 0x7d0
    call FUNCTION_24888
.branch_203:
    call FUNCTION_24950
    test eax, eax
    jne short .branch_203
    call FUNCTION_245CC
.branch_211:
    xor eax, eax
    xor edx, edx
    call FUNCTION_FF6D
    call FUNCTION_4E2
    call FUNCTION_15C5E
    cmp dword [STATE_1474_W2], 0
    je short .branch_232
    call FUNCTION_22A89
.branch_232:
    mov eax, 3
    int 0x10
    mov word [STATE_143E_W2], 0
    cmp byte [STATE_AE52_W2], 8
    je near .branch_2cb
    movzx eax, byte [STATE_AE52_W2]
    call FUNCTION_48C
    cmp word [STATE_143E_W2], 0
    je short .branch_2cb
    mov eax, CODE_3DD_W2
    mov edx, 0x78
    mov ebx, 1
    mov ecx, STATE_AF10_W2
    call FUNCTION_24BDB
    mov dword [STATE_146C_W2], eax
    call FUNCTION_24D42
    mov dword [STATE_AF10_W2], 0
    mov edx, cs
    mov eax, CODE_24A5C_W4
    mov ebx, 0x78
    call FUNCTION_FF6D
    mov eax, 0x74
    call FUNCTION_36C
    mov dword [STATE_ADDC_W2], eax
    mov eax, 0xfa
    call FUNCTION_2457C
    mov eax, dword [STATE_ADDC_W2]
    mov edx, 1
    call FUNCTION_24600
.branch_2cb:
    cmp dword [STATE_3342_W2], 0
    je short .branch_2fd
    mov eax, 0x13
    int 0x10
    mov eax, STATE_1DA_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_22F85
    mov eax, STATE_1E7_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_22F85
.branch_2fd:
    cmp word [STATE_1533_W2], 4
    jne short .branch_32e
    mov eax, 0x13
    int 0x10
    mov eax, STATE_1F4_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_22F85
    mov eax, 0x85
    call FUNCTION_188
    call FUNCTION_25282
.branch_32e:
    cmp word [STATE_143E_W2], 0
    je short .branch_33d
    call FUNCTION_245CC
.branch_33d:
    xor eax, eax
    xor edx, edx
    call FUNCTION_FF6D
    mov eax, dword [STATE_ADDC_W2]
    call FUNCTION_23898
    mov eax, dword [STATE_B160_W2]
    call FUNCTION_25114
    mov eax, dword [STATE_B164_W2]
    call FUNCTION_25114
    xor eax, eax
    add esp, 0x18
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_36f:
    push ecx
    push esi
    push edi
    sub esp, 8
    push eax
    mov edi, edx
    xor esi, esi
    movsx edx, bx
    mov ecx, 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [esp + 4], ax
    test ax, ax
    jne short .branch_398
    mov esi, 1
.branch_398:
    mov ecx, 0x64
    mov eax, ebx
    cwd
    idiv cx
    mov ebx, edx
    movsx edx, dx
    mov ecx, 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv ecx
    mov word [esp + 6], ax
    cmp si, 1
    jne short .branch_3ca
    test ax, ax
    jne short .branch_3ca
    mov esi, 2
.branch_3ca:
    movsx edx, bx
    mov ebx, 0xa
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov word [esp + 8], dx
    jmp short .branch_405
.branch_3e0:
    push 2
    movsx ecx, si
    movsx ebx, word [nosplit esp + ecx*2 + 8]
    add ebx, strict dword 0x276
    movsx edx, di
    imul ecx, ecx, 0x14
    movsx eax, word [esp + 4]
    add eax, ecx
    xor ecx, ecx
    call FUNCTION_1889D
    inc esi
.branch_405:
    cmp si, 3
    jl short .branch_3e0
    add esp, 0xc
    pop edi
    pop esi
    pop ecx
    ret
.branch_412:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    call FUNCTION_2524E
    mov edx, eax
    mov ebx, 5
    sar edx, 0x1f
    idiv ebx
    lea ebp, [edx + 0x1c]
    call FUNCTION_2524E
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    add edx, 0x1c
    mov dword [esp], edx
    call FUNCTION_2524E
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    lea esi, [edx + 0x1c]
    call FUNCTION_2524E
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    lea edi, [edx + 0x1c]
    mov eax, 0x3e8
    call FUNCTION_F2AF
    mov eax, ebx
    mov edx, 1
    mov ebx, 0x3e8
    call FUNCTION_F255
    mov eax, 0x5c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    mov eax, dword [STATE_AF38_W2]
    call FUNCTION_38
    call FUNCTION_14EDE
    xor eax, eax
    xor edx, edx
    mov ebx, 0x13f
    mov ecx, 0xc7
    call FUNCTION_20915
.branch_4aa:
    cmp byte [STATE_9D411_W4], 0
    jne near .branch_66e
    cmp byte [STATE_9D441_W4], 0
    jne near .branch_66e
    cmp byte [STATE_9D449_W4], 0
    jne near .branch_66e
    cmp byte [STATE_9D4AC_W4], 0
    jne near .branch_66e
    cmp byte [STATE_9D42C_W4], 0
    jne near .branch_66e
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x263
    xor ecx, ecx
    call FUNCTION_1889D
    cmp word [STATE_15EE_W2], 3
    jle short .branch_519
    push 2
    xor eax, eax
    xor edx, edx
    mov ebx, 0x2d4
    xor ecx, ecx
    call FUNCTION_1889D
.branch_519:
    push 1
    movsx ebx, word [STATE_1525_W2]
    push ebx
    movsx ecx, word [STATE_1523_W2]
    movsx ebx, word [STATE_1521_W2]
    mov eax, 0xffffffe2
    mov edx, 0x64
    call FUNCTION_B1D0
    lea ebx, [ebp + 0x600]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x190000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21218
    movsx ebx, word [STATE_AE3A_W2]
    mov eax, 0x7d
    xor edx, edx
    call .branch_36f
    movsx ebx, word [STATE_AE46_W2]
    mov eax, 0xc3
    mov edx, 0x13
    call .branch_36f
    lea ebx, [esi + 0x700]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x4b0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21218
    movsx ebx, word [STATE_AE3C_W2]
    mov eax, 0x7d
    mov edx, 0x32
    call .branch_36f
    movsx ebx, word [STATE_AE48_W2]
    mov eax, 0xc3
    mov edx, 0x45
    call .branch_36f
    lea ebx, [edi + 0x800]
    push ebx
    mov eax, 0x5a0000
    mov edx, 0x7d0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21218
    movsx ebx, word [STATE_AE3E_W2]
    mov eax, 0x7d
    mov edx, 0x64
    call .branch_36f
    movsx ebx, word [STATE_AE4A_W2]
    mov eax, 0xc3
    mov edx, 0x77
    call .branch_36f
    mov ebx, dword [esp]
    add ebx, strict dword 0x900
    push ebx
    mov eax, 0x5a0000
    mov edx, 0xaf0000
    mov ebx, 0xc800
    xor ecx, ecx
    call FUNCTION_21218
    movsx ebx, word [STATE_AE40_W2]
    mov eax, 0x7d
    mov edx, 0x96
    call .branch_36f
    movsx ebx, word [STATE_AE4C_W2]
    mov eax, 0xc3
    mov edx, 0xa9
    call .branch_36f
    call FUNCTION_15D6F
    jmp near .branch_4aa
.branch_66e:
    add esp, 4
    jmp near FUNCTION_B97E
.branch_676:
    push ebx
    push edx
    sub esp, 8
    movsx eax, word [STATE_151F_W2]
    mov ebx, eax
    shl ebx, 2
    add ebx, eax
    movsx edx, word [STATE_151D_W2]
    movzx dx, byte [edx + ebx + STATE_153B_W2]
    test dx, dx
    jne short .branch_6a5
    mov edx, 1
    jmp short .branch_6b2
.branch_6a5:
    cmp dx, 0x63
    jne short .branch_6b2
    mov edx, 1
    jmp short .branch_72d
.branch_6b2:
    movsx eax, dx
    mov ebx, eax
    movzx bx, byte [eax + ebx*4 + STATE_153B_W2]
    mov word [STATE_151F_W2], dx
    movsx edx, bx
    mov dword [esp], 0x64
    mov eax, edx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1523_W2], ax
    mov dword [esp + 4], 0x64
    mov eax, ebx
    cwd
    idiv word [esp + 4]
    movsx ebx, dx
    mov dword [esp], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1525_W2], ax
    mov dword [esp], 0xa
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv dword [esp]
    mov word [STATE_1521_W2], dx
    mov word [STATE_151D_W2], 0
    xor edx, edx
.branch_72d:
    mov eax, edx
    add esp, 8
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x34
    push eax
    cwde
    shl eax, 5
    mov edx, dword [eax + STATE_C552C_W4]
    and edx, strict dword 0xffff
    mov dword [esp + 8], edx
    mov dx, word [eax + STATE_C5510_W4]
    mov dword [esp + 0x30], edx
    add dx, word [eax + STATE_C5512_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x34], eax
    mov dword [esp + 0x24], 0
    mov dword [esp + 0x28], 0
    movsx ecx, word [esp + 0x30]
    jmp short .branch_79d
.branch_783:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    add dword [esp + 0x24], edx
    mov eax, dword [eax + STATE_CD514_W4]
    add dword [esp + 0x28], eax
    inc ecx
.branch_79d:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_783
    movsx edx, word [esp + 0x30]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 0x24]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x24], eax
    mov eax, dword [esp + 0x28]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x28], eax
    cmp dword [esp + 8], 6
    je short .branch_7e0
    cmp dword [esp + 8], 8
    jne near .branch_8d7
.branch_7e0:
    movsx ebx, word [esp]
    mov edx, ebx
    shl edx, 5
    mov eax, STATE_C5510_W4
    add eax, edx
    add eax, 8
    call FUNCTION_1A92D
    mov ecx, eax
    test eax, eax
    jl short .branch_868
    cmp dword [esp + 8], 8
    jne short .branch_817
    mov eax, dword [edx + STATE_C5518_W4]
    add eax, dword [edx + STATE_C5524_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_81d
.branch_817:
    mov edx, dword [edx + STATE_C5524_W4]
.branch_81d:
    mov esi, ecx
    shl esi, 2
    cmp edx, dword [esi + STATE_92210_W4]
    jne short .branch_85d
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C5524_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_1A9C6
    shl eax, 5
    mov eax, dword [eax + STATE_C5518_W4]
    mov dword [esi + STATE_92210_W4], eax
    jmp near .branch_8d7
.branch_85d:
    mov dword [esi + STATE_92210_W4], edx
    jmp near .branch_8d7
.branch_868:
    mov eax, dword [edx + STATE_C5518_W4]
    cmp eax, dword [edx + STATE_C5524_W4]
    jne short .branch_893
    mov edx, eax
    mov eax, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_1A9C6
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C5518_W4]
    jmp short .branch_8ac
.branch_893:
    cmp dword [esp + 8], 8
    jne short .branch_8a6
    add eax, dword [edx + STATE_C5524_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_8ac
.branch_8a6:
    mov edx, dword [edx + STATE_C5524_W4]
.branch_8ac:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C5510_W4
    add eax, 8
    mov ebx, 0x80
    call FUNCTION_1A959
    test eax, eax
    jl short .branch_8d7
    mov eax, 0x4a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_8d7:
    cmp dword [esp + 8], 7
    je short .branch_8e9
    cmp dword [esp + 8], 8
    jne near .branch_9e6
.branch_8e9:
    movsx ebx, word [esp]
    mov edx, ebx
    shl edx, 5
    mov eax, STATE_C5510_W4
    add eax, edx
    add eax, 0x14
    call FUNCTION_1A92D
    mov ecx, eax
    test eax, eax
    jl short .branch_971
    cmp dword [esp + 8], 8
    jne short .branch_920
    mov eax, dword [edx + STATE_C5518_W4]
    add eax, dword [edx + STATE_C5524_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_926
.branch_920:
    mov edx, dword [edx + STATE_C5518_W4]
.branch_926:
    mov esi, ecx
    shl esi, 2
    cmp edx, dword [esi + STATE_92210_W4]
    jne short .branch_966
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C5518_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1A9C6
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    mov dword [esi + STATE_92210_W4], eax
    jmp near .branch_9e6
.branch_966:
    mov dword [esi + STATE_92210_W4], edx
    jmp near .branch_9e6
.branch_971:
    mov eax, dword [edx + STATE_C5524_W4]
    cmp eax, dword [edx + STATE_C5518_W4]
    jne short .branch_99c
    mov edx, eax
    mov eax, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1A9C6
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    jmp short .branch_9bb
.branch_99c:
    cmp dword [esp + 8], 8
    jne short .branch_9b5
    mov eax, dword [edx + STATE_C5518_W4]
    add eax, dword [edx + STATE_C5524_W4]
    mov edx, eax
    sar edx, 1
    jmp short .branch_9bb
.branch_9b5:
    mov edx, dword [edx + STATE_C5518_W4]
.branch_9bb:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C5510_W4
    add eax, 0x14
    mov ebx, 0x80
    call FUNCTION_1A959
    test eax, eax
    jl short .branch_9e6
    mov eax, 0x4c
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_9e6:
    cmp dword [esp + 8], 0x14
    je short .branch_9f8
    cmp dword [esp + 8], 0x15
    jne near .branch_afa
.branch_9f8:
    movsx edi, word [esp]
    mov esi, edi
    shl esi, 5
    mov eax, STATE_C5510_W4
    add eax, esi
    add eax, 0x14
    call FUNCTION_1A92D
    mov ebp, eax
    test eax, eax
    jl short .branch_a73
    mov edx, dword [esi + STATE_C5518_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1A9C6
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    shl ebp, 2
    cmp edx, dword [ebp + STATE_92210_W4]
    jne short .branch_a68
    mov edx, dword [esi + STATE_C5518_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1A9C6
    shl eax, 5
    mov eax, dword [eax + STATE_C5524_W4]
    mov dword [ebp + STATE_92210_W4], eax
    jmp near .branch_afa
.branch_a68:
    mov dword [ebp + STATE_92210_W4], edx
    jmp near .branch_afa
.branch_a73:
    mov edx, dword [esi + STATE_C5524_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_1A9C6
    mov edx, eax
    cwde
    cmp eax, -1
    jne short .branch_ac0
    cmp dword [esp + 8], 0x14
    jne short .branch_aa7
    mov edx, dword [esi + STATE_C5524_W4]
    mov eax, edi
    mov ebx, 0xffffffff
    mov ecx, ebx
    jmp short .branch_ab9
.branch_aa7:
    mov edx, dword [esi + STATE_C5524_W4]
    mov eax, edi
    mov ebx, 1
    mov ecx, 0xffffffff
.branch_ab9:
    call FUNCTION_1A9C6
    mov edx, eax
.branch_ac0:
    movsx edx, dx
    shl edx, 5
    mov edx, dword [edx + STATE_C5524_W4]
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C5510_W4
    add eax, 0x14
    mov ebx, 0x80
    call FUNCTION_1A959
    test eax, eax
    jl short .branch_afa
    mov eax, 0x4e
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
.branch_afa:
    cmp dword [esp + 8], 9
    jne near .branch_dee
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_b4e
.branch_b1a:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    cmp edx, dword [esp + 0x24]
    je short .branch_b37
    mov eax, dword [eax + STATE_CD514_W4]
    cmp eax, dword [esp + 0x28]
    jne short .branch_b4d
.branch_b37:
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_b48
    mov word [esp + 4], cx
    jmp short .branch_b4d
.branch_b48:
    mov word [esp + 6], cx
.branch_b4d:
    inc ecx
.branch_b4e:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_b1a
    xor ebp, ebp
.branch_b59:
    movsx edx, word [nosplit esp + ebp*2 + 4]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_CD510_W4]
    cmp ebx, dword [esp + 0x24]
    jne near .branch_cd0
    mov eax, dword [eax + STATE_CD514_W4]
    cmp eax, dword [esp + 0x28]
    jne near .branch_cd0
    lea ecx, [edx - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_b94
    movsx ecx, word [esp + 0x34]
.branch_b94:
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0x1c], eax
    movsx edx, word [esp + eax + 4]
    shl edx, 5
    movsx eax, word [edx + STATE_CD518_W4]
    shl eax, 5
    mov edi, ecx
    shl edi, 5
    mov ecx, dword [edi + STATE_CD510_W4]
    add ecx, dword [eax + STATE_CD510_W4]
    sar ecx, 1
    sub ecx, dword [edx + STATE_CD510_W4]
    mov esi, dword [edi + STATE_CD514_W4]
    add esi, dword [eax + STATE_CD514_W4]
    sar esi, 1
    sub esi, dword [edx + STATE_CD514_W4]
    mov ebx, STATE_CD510_W4
    add ebx, edi
    mov dword [esp + 0x14], ebx
    mov ebx, STATE_CD510_W4
    add ebx, edx
    test ecx, ecx
    je short .branch_c59
    movsx ecx, word [eax + STATE_CD518_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CD510_W4]
    sub ecx, dword [eax + STATE_CD510_W4]
    mov edx, dword [edx + STATE_CD510_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_1A959
    mov edx, dword [edi + STATE_CD510_W4]
    add edx, ecx
    mov eax, dword [esp + 0x14]
    mov ebx, 4
    call FUNCTION_1A959
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    add edx, ecx
    add eax, strict dword STATE_CD510_W4
    jmp near .branch_dcc
.branch_c59:
    test esi, esi
    je near .branch_dd6
    movsx esi, word [eax + STATE_CD518_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CD514_W4]
    sub esi, dword [eax + STATE_CD514_W4]
    mov edx, dword [edx + STATE_CD514_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_1A959
    mov edx, dword [edi + STATE_CD514_W4]
    add edx, esi
    mov eax, dword [esp + 0x14]
    add eax, 4
    mov ebx, 4
    call FUNCTION_1A959
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    add edx, esi
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    jmp near .branch_dcc
.branch_cd0:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_ce4
    movsx ecx, word [esp + 0x34]
.branch_ce4:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx esi, word [eax + STATE_CD518_W4]
    shl esi, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CD510_W4]
    add ecx, dword [esi + STATE_CD510_W4]
    sar ecx, 1
    sub ecx, dword [eax + STATE_CD510_W4]
    mov ebx, dword [edx + STATE_CD514_W4]
    mov dword [esp + 0x2c], ebx
    mov ebx, dword [esi + STATE_CD514_W4]
    add dword [esp + 0x2c], ebx
    mov esi, dword [esp + 0x2c]
    sar esi, 1
    sub esi, dword [eax + STATE_CD514_W4]
    mov ebx, STATE_CD510_W4
    add ebx, edx
    mov dword [esp + 0x10], ebx
    add eax, strict dword STATE_CD510_W4
    test ecx, ecx
    je short .branch_d84
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1A959
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x10]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    mov edx, ecx
    jmp short .branch_dcc
.branch_d84:
    test esi, esi
    je short .branch_dd6
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1A959
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x10]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    mov edx, esi
.branch_dcc:
    mov ebx, 4
    call FUNCTION_1A959
.branch_dd6:
    inc ebp
    cmp ebp, 2
    jl near .branch_b59
    mov eax, 0x4a
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_dee:
    cmp dword [esp + 8], 0xd
    jne near .branch_e6a
    xor ecx, ecx
    jmp short .branch_e5f
.branch_dfd:
    lea eax, [ecx + ecx]
    mov dx, word [eax + STATE_61B4_W2]
    cmp dx, word [esp]
    jne short .branch_e5e
    cmp word [eax + STATE_6074_W2], 0
    jne short .branch_e4e
    mov dx, word [eax + STATE_5FF4_W2]
    cmp dx, word [eax + STATE_6134_W2]
    jne short .branch_e45
    mov dx, word [eax + STATE_60B4_W2]
    mov word [eax + STATE_6074_W2], dx
    mov eax, 0x16
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    jmp short .branch_e5e
.branch_e45:
    mov dx, word [eax + STATE_60B4_W2]
    jmp short .branch_e55
.branch_e4e:
    mov dx, word [eax + STATE_6074_W2]
.branch_e55:
    neg edx
    mov word [eax + STATE_6074_W2], dx
.branch_e5e:
    inc ecx
.branch_e5f:
    movsx eax, word [STATE_B178_W2]
    cmp ecx, eax
    jl short .branch_dfd
.branch_e6a:
    cmp dword [esp + 8], 0x10
    jne near .branch_122a
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_eaf
.branch_e8a:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CD52C_W4], 6
    jne short .branch_eae
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_ea9
    mov word [esp + 4], cx
    jmp short .branch_eae
.branch_ea9:
    mov word [esp + 6], cx
.branch_eae:
    inc ecx
.branch_eaf:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_e8a
    xor ebp, ebp
.branch_eba:
    movsx esi, word [nosplit esp + ebp*2 + 4]
    mov eax, esi
    shl eax, 5
    movsx edx, word [eax + STATE_CD518_W4]
    shl edx, 5
    mov ecx, dword [eax + STATE_CD510_W4]
    add ecx, dword [edx + STATE_CD510_W4]
    sar ecx, 1
    cmp ecx, dword [esp + 0x24]
    jne near .branch_10ca
    mov eax, dword [eax + STATE_CD514_W4]
    add eax, dword [edx + STATE_CD514_W4]
    sar eax, 1
    cmp eax, dword [esp + 0x28]
    jne near .branch_10ca
    lea ecx, [esi - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_f0f
    movsx ecx, word [esp + 0x34]
.branch_f0f:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    shl ecx, 5
    mov dword [esp + 0x20], ecx
    mov ecx, dword [ecx + STATE_CD510_W4]
    sub ecx, dword [eax + STATE_CD510_W4]
    mov esi, dword [esp + 0x20]
    mov esi, dword [esi + STATE_CD514_W4]
    sub esi, dword [eax + STATE_CD514_W4]
    mov edx, STATE_CD510_W4
    add edx, dword [esp + 0x20]
    mov dword [esp + 0xc], edx
    mov ebx, STATE_CD510_W4
    add ebx, eax
    test ecx, ecx
    je near .branch_1009
    movsx edx, word [eax + STATE_CD518_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CD518_W4]
    shl edx, 5
    movsx ecx, word [edx + STATE_CD518_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CD510_W4]
    sub ecx, dword [edx + STATE_CD510_W4]
    mov edx, dword [eax + STATE_CD510_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_1A959
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CD510_W4]
    add edx, ecx
    mov eax, dword [esp + 0xc]
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    add edx, ecx
    add eax, strict dword STATE_CD510_W4
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD510_W4]
    add edx, ecx
    add eax, strict dword STATE_CD510_W4
    jmp near .branch_1208
.branch_1009:
    test esi, esi
    je near .branch_1212
    movsx edx, word [eax + STATE_CD518_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CD518_W4]
    shl edx, 5
    movsx esi, word [edx + STATE_CD518_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CD514_W4]
    sub esi, dword [edx + STATE_CD514_W4]
    mov edx, dword [eax + STATE_CD514_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_1A959
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CD514_W4]
    add edx, esi
    mov eax, dword [esp + 0xc]
    add eax, 4
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    add edx, esi
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD514_W4]
    add edx, esi
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    jmp near .branch_1208
.branch_10ca:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_10de
    movsx ecx, word [esp + 0x34]
.branch_10de:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CD510_W4]
    sub ecx, dword [eax + STATE_CD510_W4]
    mov esi, dword [edx + STATE_CD514_W4]
    sub esi, dword [eax + STATE_CD514_W4]
    mov ebx, STATE_CD510_W4
    add ebx, edx
    mov dword [esp + 0x18], ebx
    add eax, strict dword STATE_CD510_W4
    test ecx, ecx
    je short .branch_118a
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1A959
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x18]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    mov edx, ecx
    jmp near .branch_1208
.branch_118a:
    test esi, esi
    je near .branch_1212
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1A959
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x18]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_1A959
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD518_W4]
    shl eax, 5
    add eax, strict dword STATE_CD510_W4
    add eax, 4
    mov edx, esi
.branch_1208:
    mov ebx, 4
    call FUNCTION_1A959
.branch_1212:
    inc ebp
    cmp ebp, 2
    jl near .branch_eba
    mov eax, 0x17
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
.branch_122a:
    add esp, 0x38
    jmp near FUNCTION_B97E
    push ebx
    push ecx
    push edx
    push esi
    movsx edx, ax
    mov eax, edx
    shl eax, 2
    add eax, edx
    shl eax, 3
    mov ebx, dword [eax + STATE_9D530_W4]
    and ebx, strict dword 0xffff
    cmp ebx, 2
    jne short .branch_1287
    push 9
    movsx ebx, word [eax + STATE_9D52C_W4]
    push ebx
    push 0x64
    movsx ebx, word [eax + STATE_9D522_W4]
    push ebx
    mov esi, dword [eax + STATE_9D518_W4]
    mov ecx, dword [eax + STATE_9D514_W4]
    mov ebx, dword [eax + STATE_9D510_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, ecx
    mov ecx, esi
    call FUNCTION_3EEC
.branch_1287:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    mov ebx, eax
    cmp word [STATE_15EA_W2], 5
    jne short .branch_12aa
    cwde
    mov word [nosplit eax*2 + STATE_AEEC_W2], 0xa0
    xor eax, eax
    pop ecx
    pop ebx
    ret
.branch_12aa:
    test dx, dx
    jle short .branch_12e3
    cwde
    add eax, eax
    cmp word [eax + STATE_AEEC_W2], strict word 0xa0
    jge short .branch_12df
    add word [eax + STATE_AEEC_W2], dx
    cmp word [eax + STATE_AEEC_W2], strict word 0xa0
    jle short .branch_12d8
    mov word [eax + STATE_AEEC_W2], 0xa0
.branch_12d8:
    mov ecx, 1
    jmp short .branch_1328
.branch_12df:
    xor ecx, ecx
    jmp short .branch_1328
.branch_12e3:
    mov ax, word [STATE_1485_W2]
    cmp ax, strict word 1
    jb short .branch_1313
    jbe short .branch_12f9
    cmp ax, strict word 3
    je short .branch_1305
    jmp short .branch_1313
.branch_12f9:
    movsx eax, dx
    call FUNCTION_2529D
    sar eax, 1
    jmp short .branch_131b
.branch_1305:
    movsx eax, dx
    call FUNCTION_2529D
    mov edx, eax
    add edx, eax
    jmp short .branch_131d
.branch_1313:
    movsx eax, dx
    call FUNCTION_2529D
.branch_131b:
    mov edx, eax
.branch_131d:
    movsx eax, bx
    sub word [nosplit eax*2 + STATE_AEEC_W2], dx
.branch_1328:
    movsx eax, bx
    add eax, eax
    cmp word [eax + STATE_AEEC_W2], 0
    jg short .branch_136c
    mov edx, dword [STATE_AF10_W2]
    mov dword [STATE_AEB0_W2], edx
    mov word [eax + STATE_AEEC_W2], 0
    call FUNCTION_2524E
    test al, 1
    je short .branch_135c
    mov eax, 9
    jmp short .branch_1361
.branch_135c:
    mov eax, 0xa
.branch_1361:
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_53A
    jmp short .branch_13b6
.branch_136c:
    cmp word [eax + STATE_AEEC_W2], 8
    jge short .branch_1390
    mov byte [STATE_EECF9_W4], 9
.branch_137d:
    mov eax, 0x58
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_53A
    jmp short .branch_13bd
.branch_1390:
    cmp word [eax + STATE_AEEC_W2], 0x12
    jge short .branch_13a3
    mov byte [STATE_EECF9_W4], 0xb
    jmp short .branch_137d
.branch_13a3:
    cmp word [eax + STATE_AEEC_W2], 0x19
    jge short .branch_13b6
    mov byte [STATE_EECF9_W4], 0xd
    jmp short .branch_137d
.branch_13b6:
    mov byte [STATE_EECF9_W4], 0xf
.branch_13bd:
    movsx eax, cx
    pop ecx
    pop ebx
    ret
    mov eax, edx
    cmp word [STATE_15EA_W2], 5
    jne short .branch_13df
    movsx eax, dx
    mov word [nosplit eax*2 + STATE_14B9_W2], 0xa0
    xor eax, eax
    ret
.branch_13df:
    test bx, bx
    jle short .branch_1415
    movsx eax, dx
    add eax, eax
    cmp word [eax + STATE_14B9_W2], strict word 0xa0
    jge short .branch_1434
    add word [eax + STATE_14B9_W2], bx
    cmp word [eax + STATE_14B9_W2], strict word 0xa0
    jle short .branch_140f
    mov word [eax + STATE_14B9_W2], 0xa0
.branch_140f:
    mov eax, 1
    ret
.branch_1415:
    movsx eax, dx
    add eax, eax
    add word [eax + STATE_14B9_W2], bx
    cmp word [eax + STATE_14B9_W2], 0
    jge short .branch_1434
    mov word [eax + STATE_14B9_W2], 0
.branch_1434:
    xor eax, eax
    ret
    cmp word [STATE_15EA_W2], 5
    jne short .branch_144f
    cwde
    mov word [nosplit eax*2 + STATE_AEF0_W2], 0xa0
    xor eax, eax
    ret
.branch_144f:
    test dx, dx
    jle short .branch_1483
    cwde
    add eax, eax
    cmp word [eax + STATE_AEF0_W2], strict word 0xa0
    jge short .branch_14a0
    add word [eax + STATE_AEF0_W2], dx
    cmp word [eax + STATE_AEF0_W2], strict word 0xa0
    jle short .branch_147d
    mov word [eax + STATE_AEF0_W2], 0xa0
.branch_147d:
    mov eax, 1
    ret
.branch_1483:
    cwde
    add eax, eax
    add word [eax + STATE_AEF0_W2], dx
    cmp word [eax + STATE_AEF0_W2], 0
    jge short .branch_14a0
    mov word [eax + STATE_AEF0_W2], 0
.branch_14a0:
    xor eax, eax
    ret
%elif EDITION == 3
.branch_0:
    cmp ax, strict word 4
    je short .branch_38
    jmp near .branch_10d
.branch_b:
    test ax, ax
    jbe short .branch_1b
    cmp ax, strict word 1
    je short .branch_2c
    jmp near .branch_10d
.branch_1b:
    xor eax, eax
    call FUNCTION_6B96
    call FUNCTION_6774
    jmp near .branch_10d
.branch_2c:
    xor eax, eax
    call FUNCTION_6094
    jmp near .branch_10d
.branch_38:
    xor eax, eax
    call FUNCTION_6572
    jmp near .branch_10d
.branch_44:
    mov word [STATE_15ED_W2], 0
    mov dword [STATE_AF58_W2], 0
    mov dword [STATE_AF44_W2], 0
    mov dword [STATE_92A8_W2], 0
    mov word [STATE_3416_W2], 0
    mov word [STATE_3418_W2], 0
    mov word [STATE_341A_W2], 0
    mov word [STATE_341C_W2], 0
    mov word [STATE_341E_W2], 0
    mov word [STATE_3420_W2], 0
    mov word [STATE_3410_W2], 0
    mov word [STATE_15D7_W2], 0
    mov word [STATE_33FA_W2], 1
    mov dword [STATE_33FC_W2], 1
    mov dword [STATE_3400_W2], 1
    mov dword [STATE_3404_W2], 1
    mov dword [STATE_3408_W2], 0x11
    mov dword [STATE_340C_W2], 2
    mov word [STATE_15D1_W2], 0
    mov eax, 0x3e8
    call FUNCTION_76D1
    jmp near FUNCTION_D2F
.branch_106:
    xor eax, eax
    call FUNCTION_6304
.branch_10d:
    cmp word [STATE_15D1_W2], 0
    jne short .branch_179
    cmp word [STATE_15ED_W2], 9
    je short .branch_179
    movsx eax, word [STATE_EEE72_W4]
    movsx eax, word [nosplit eax*2 + STATE_AFDC_W2]
    shl eax, 5
    cmp dword [eax + STATE_C56D4_W4], strict dword 0xffff
    je short .branch_179
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_5B77
    mov ax, word [STATE_15ED_W2]
    cmp ax, strict word 3
    jb near .branch_b
    jbe near .branch_44
    cmp ax, strict word 8
    jb near .branch_0
    jbe short .branch_106
    cmp ax, strict word 9
    je near .branch_240
    jmp short .branch_10d
.branch_179:
    mov byte [STATE_9D5B9_W4], 0
    movzx ecx, byte [STATE_B4C5_W2]
    mov eax, 0x2f8
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov dword [STATE_AF44_W2], eax
.branch_198:
    cmp word [STATE_15D1_W2], 1
    jne near .branch_240
    cmp dword [STATE_AF44_W2], 0
    jl near .branch_240
    cmp dword [STATE_3400_W2], 0
    je short .branch_1d8
    mov eax, dword [STATE_B0B8_W2]
    sub eax, dword [STATE_B05C_W2]
    cmp eax, 0x78
    jle short .branch_21b
    mov dword [STATE_3400_W2], 0
    jmp short .branch_21b
.branch_1d8:
    mov eax, dword [STATE_AF44_W2]
    dec dword [STATE_AF44_W2]
    mov ax, word [STATE_AFB4_W2]
    add eax, strict dword 0x10
    and ah, 7
    mov word [STATE_AFB4_W2], ax
    mov eax, dword [STATE_AF4C_W2]
    shl eax, 5
    mov edx, dword [eax + STATE_C56CC_W4]
    sub edx, strict dword 0x1e00
    mov dword [STATE_71C0_W2], edx
    add dword [eax + STATE_C56CC_W4], strict dword 0x200
.branch_21b:
    mov eax, dword [STATE_AF5C_W2]
    shl eax, 5
    mov byte [eax + STATE_CD6C3_W4], 0xf6
    xor eax, eax
    mov edx, 0x100
    call FUNCTION_5B77
    call FUNCTION_6774
    jmp near .branch_198
.branch_240:
    mov dword [STATE_342A_W2], 0
    cmp word [STATE_15EF_W2], 3
    jne short .branch_276
    cmp word [STATE_15D1_W2], 9
    jne short .branch_276
    call FUNCTION_1C9EC
    mov word [STATE_15E5_W2], 0xffff
    mov dword [STATE_342A_W2], 1
.branch_276:
    xor eax, eax
.branch_278:
    inc eax
    cmp eax, strict dword 0x10000
    jl short .branch_278
    cmp word [STATE_14FA_W2], 0
    je short .branch_28f
    call FUNCTION_1C9EC
.branch_28f:
    xor eax, eax
    xor edx, edx
    call FUNCTION_8391
    call FUNCTION_52A
    call FUNCTION_E082
    cmp word [esp + 0x14], 2
    je short .branch_2b1
    mov eax, 3
    int 0x10
.branch_2b1:
    mov word [STATE_14FA_W2], 0
    cmp byte [STATE_AFFA_W2], 8
    je near .branch_34c
    movzx eax, byte [STATE_AFFA_W2]
    call FUNCTION_4D4
    cmp word [STATE_14FA_W2], 0
    je short .branch_34c
    mov eax, CODE_426_W2
    mov edx, 0x78
    mov ebx, 1
    mov ecx, STATE_B0B8_W2
    call FUNCTION_1CFFB
    mov dword [STATE_1528_W2], eax
    call FUNCTION_1D162
    mov dword [STATE_B0B8_W2], 0
    mov edx, cs
    mov eax, CODE_1CE7C_W4
    mov ebx, 0x78
    call FUNCTION_8391
    mov eax, 0x74
    call FUNCTION_3B5
    mov dword [STATE_AF40_W2], eax
    movsx eax, word [STATE_14FC_W2]
    mov eax, dword [eax*4 + STATE_14D0_W2]
    call FUNCTION_1C99C
    mov eax, dword [STATE_AF40_W2]
    mov edx, 1
    call FUNCTION_1CA20
.branch_34c:
    cmp dword [STATE_342A_W2], 1
    jne short .branch_37c
    mov eax, 0x13
    int 0x10
    mov eax, STATE_206_W2
    mov edx, 0xa0
    xor ebx, ebx
    call FUNCTION_1B3A9
    mov eax, 0x85
    call FUNCTION_1D1
    call FUNCTION_1D6A8
.branch_37c:
    cmp word [STATE_14FA_W2], 0
    je short .branch_38b
    call FUNCTION_1C9EC
.branch_38b:
    xor eax, eax
    xor edx, edx
    call FUNCTION_8391
    mov eax, dword [STATE_AF40_W2]
    call FUNCTION_1BCB8
    mov eax, dword [STATE_B308_W2]
    call FUNCTION_1D574
    mov eax, dword [STATE_B30C_W2]
    call FUNCTION_1D574
    mov eax, STATE_217_W2
    mov edx, STATE_213_W2
    call FUNCTION_1D393
    mov esi, eax
    mov ebp, eax
    test eax, eax
    je near .branch_518
    mov eax, STATE_AFF8_W2
    mov edx, 0x17
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B366_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B38D_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B3B4_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B3DB_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B402_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B429_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B450_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B477_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov eax, STATE_B49E_W2
    mov edx, 0x27
    mov ebx, 1
    mov ecx, esi
    call FUNCTION_1D6C3
    mov al, byte [STATE_3408_W2]
    mov byte [STATE_15E7_W2], al
    mov al, byte [STATE_340C_W2]
    mov byte [STATE_15E8_W2], al
    cmp word [STATE_15F5_W2], 0
    je short .branch_4da
    mov byte [STATE_15EB_W2], 8
    mov al, byte [STATE_15F1_W2]
    mov byte [STATE_15EC_W2], al
    jmp short .branch_4fb
.branch_4da:
    cmp word [STATE_15ED_W2], 9
    jne short .branch_4ed
    mov byte [STATE_15EB_W2], 9
    jmp short .branch_4f4
.branch_4ed:
    mov byte [STATE_15EB_W2], 1
.branch_4f4:
    mov byte [STATE_15EC_W2], 0
.branch_4fb:
    mov eax, STATE_15E7_W2
    mov edx, 6
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_1D6C3
    mov eax, ebp
    call FUNCTION_1D574
.branch_518:
    xor eax, eax
    add esp, 0x18
    pop ebp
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
    sub esp, 0x34
    push eax
    cwde
    shl eax, 5
    mov edx, dword [eax + STATE_C56D4_W4]
    and edx, strict dword 0xffff
    mov dword [esp + 8], edx
    mov dx, word [eax + STATE_C56B8_W4]
    mov dword [esp + 0x30], edx
    add dx, word [eax + STATE_C56BA_W4]
    mov eax, edx
    dec eax
    mov dword [esp + 0x34], eax
    mov dword [esp + 0x24], 0
    mov dword [esp + 0x28], 0
    movsx ecx, word [esp + 0x30]
    jmp short .branch_58b
.branch_571:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    add dword [esp + 0x24], edx
    mov eax, dword [eax + STATE_CD6BC_W4]
    add dword [esp + 0x28], eax
    inc ecx
.branch_58b:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_571
    movsx edx, word [esp + 0x30]
    sub eax, edx
    lea ebx, [eax + 1]
    mov eax, dword [esp + 0x24]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x24], eax
    mov eax, dword [esp + 0x28]
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 0x28], eax
    cmp dword [esp + 8], 6
    je short .branch_5ce
    cmp dword [esp + 8], 8
    jne near .branch_6cc
.branch_5ce:
    movsx edx, word [esp]
    mov ebx, edx
    shl ebx, 5
    mov eax, STATE_C56B8_W4
    add eax, ebx
    add eax, 8
    call FUNCTION_12D51
    mov ecx, eax
    test eax, eax
    jl short .branch_656
    cmp dword [esp + 8], 8
    jne short .branch_605
    mov eax, dword [ebx + STATE_C56C0_W4]
    add eax, dword [ebx + STATE_C56CC_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_60b
.branch_605:
    mov ebx, dword [ebx + STATE_C56CC_W4]
.branch_60b:
    mov esi, ecx
    shl esi, 2
    cmp ebx, dword [esi + STATE_923B8_W4]
    jne short .branch_64b
    movsx edx, word [esp]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_C56CC_W4]
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_12DEA
    shl eax, 5
    mov eax, dword [eax + STATE_C56C0_W4]
    mov dword [esi + STATE_923B8_W4], eax
    jmp near .branch_6cc
.branch_64b:
    mov dword [esi + STATE_923B8_W4], ebx
    jmp near .branch_6cc
.branch_656:
    mov eax, dword [ebx + STATE_C56C0_W4]
    cmp eax, dword [ebx + STATE_C56CC_W4]
    jne short .branch_683
    mov ebx, eax
    mov eax, edx
    mov edx, ebx
    mov ebx, 0xffffffff
    mov ecx, ebx
    call FUNCTION_12DEA
    mov ebx, eax
    shl ebx, 5
    mov ebx, dword [ebx + STATE_C56C0_W4]
    jmp short .branch_69c
.branch_683:
    cmp dword [esp + 8], 8
    jne short .branch_696
    add eax, dword [ebx + STATE_C56CC_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_69c
.branch_696:
    mov ebx, dword [ebx + STATE_C56CC_W4]
.branch_69c:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C56B8_W4
    add eax, 8
    mov edx, ebx
    mov ebx, 0x80
    call FUNCTION_12D7D
    test eax, eax
    jl short .branch_6cc
    mov eax, 0x4a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_6cc:
    cmp dword [esp + 8], 7
    je short .branch_6de
    cmp dword [esp + 8], 8
    jne near .branch_7de
.branch_6de:
    movsx edx, word [esp]
    mov ebx, edx
    shl ebx, 5
    mov eax, STATE_C56B8_W4
    add eax, ebx
    add eax, 0x14
    call FUNCTION_12D51
    mov ecx, eax
    test eax, eax
    jl short .branch_762
    cmp dword [esp + 8], 8
    jne short .branch_715
    mov eax, dword [ebx + STATE_C56C0_W4]
    add eax, dword [ebx + STATE_C56CC_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_71b
.branch_715:
    mov ebx, dword [ebx + STATE_C56C0_W4]
.branch_71b:
    mov esi, ecx
    shl esi, 2
    cmp ebx, dword [esi + STATE_923B8_W4]
    jne short .branch_757
    movsx eax, word [esp]
    mov edx, eax
    shl edx, 5
    mov edx, dword [edx + STATE_C56C0_W4]
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_12DEA
    shl eax, 5
    mov eax, dword [eax + STATE_C56CC_W4]
    mov dword [esi + STATE_923B8_W4], eax
    jmp near .branch_7de
.branch_757:
    mov dword [esi + STATE_923B8_W4], ebx
    jmp near .branch_7de
.branch_762:
    mov eax, dword [ebx + STATE_C56CC_W4]
    cmp eax, dword [ebx + STATE_C56C0_W4]
    jne short .branch_78f
    mov ebx, eax
    mov eax, edx
    mov edx, ebx
    mov ebx, 1
    mov ecx, ebx
    call FUNCTION_12DEA
    mov ebx, eax
    shl ebx, 5
    mov ebx, dword [ebx + STATE_C56CC_W4]
    jmp short .branch_7ae
.branch_78f:
    cmp dword [esp + 8], 8
    jne short .branch_7a8
    mov eax, dword [ebx + STATE_C56C0_W4]
    add eax, dword [ebx + STATE_C56CC_W4]
    mov ebx, eax
    sar ebx, 1
    jmp short .branch_7ae
.branch_7a8:
    mov ebx, dword [ebx + STATE_C56C0_W4]
.branch_7ae:
    movsx eax, word [esp]
    shl eax, 5
    add eax, strict dword STATE_C56B8_W4
    add eax, 0x14
    mov edx, ebx
    mov ebx, 0x80
    call FUNCTION_12D7D
    test eax, eax
    jl short .branch_7de
    mov eax, 0x4c
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_7de:
    cmp dword [esp + 8], 9
    jne near .branch_ad5
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_832
.branch_7fe:
    mov eax, ecx
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    cmp edx, dword [esp + 0x24]
    je short .branch_81b
    mov eax, dword [eax + STATE_CD6BC_W4]
    cmp eax, dword [esp + 0x28]
    jne short .branch_831
.branch_81b:
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_82c
    mov word [esp + 4], cx
    jmp short .branch_831
.branch_82c:
    mov word [esp + 6], cx
.branch_831:
    inc ecx
.branch_832:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_7fe
    xor ebp, ebp
.branch_83d:
    movsx edx, word [nosplit esp + ebp*2 + 4]
    mov eax, edx
    shl eax, 5
    mov ebx, dword [eax + STATE_CD6B8_W4]
    cmp ebx, dword [esp + 0x24]
    jne near .branch_9b4
    mov eax, dword [eax + STATE_CD6BC_W4]
    cmp eax, dword [esp + 0x28]
    jne near .branch_9b4
    lea ecx, [edx - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_878
    movsx ecx, word [esp + 0x34]
.branch_878:
    lea eax, [byte ebp + ebp + 0]
    mov dword [esp + 0x1c], eax
    movsx edx, word [esp + eax + 4]
    shl edx, 5
    movsx eax, word [edx + STATE_CD6C0_W4]
    shl eax, 5
    mov edi, ecx
    shl edi, 5
    mov ecx, dword [edi + STATE_CD6B8_W4]
    add ecx, dword [eax + STATE_CD6B8_W4]
    sar ecx, 1
    sub ecx, dword [edx + STATE_CD6B8_W4]
    mov esi, dword [edi + STATE_CD6BC_W4]
    add esi, dword [eax + STATE_CD6BC_W4]
    sar esi, 1
    sub esi, dword [edx + STATE_CD6BC_W4]
    mov ebx, STATE_CD6B8_W4
    add ebx, edi
    mov dword [esp + 0xc], ebx
    mov ebx, STATE_CD6B8_W4
    add ebx, edx
    test ecx, ecx
    je short .branch_93d
    movsx ecx, word [eax + STATE_CD6C0_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CD6B8_W4]
    sub ecx, dword [eax + STATE_CD6B8_W4]
    mov edx, dword [edx + STATE_CD6B8_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_12D7D
    mov edx, dword [edi + STATE_CD6B8_W4]
    add edx, ecx
    mov eax, dword [esp + 0xc]
    mov ebx, 4
    call FUNCTION_12D7D
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    add edx, ecx
    add eax, strict dword STATE_CD6B8_W4
    jmp near .branch_ab0
.branch_93d:
    test esi, esi
    je near .branch_aba
    movsx esi, word [eax + STATE_CD6C0_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CD6BC_W4]
    sub esi, dword [eax + STATE_CD6BC_W4]
    mov edx, dword [edx + STATE_CD6BC_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_12D7D
    mov edx, dword [edi + STATE_CD6BC_W4]
    add edx, esi
    mov eax, dword [esp + 0xc]
    add eax, 4
    mov ebx, 4
    call FUNCTION_12D7D
    mov eax, dword [esp + 0x1c]
    movsx eax, word [esp + eax + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    add edx, esi
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    jmp near .branch_ab0
.branch_9b4:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_9c8
    movsx ecx, word [esp + 0x34]
.branch_9c8:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx esi, word [eax + STATE_CD6C0_W4]
    shl esi, 5
    mov edx, ecx
    shl edx, 5
    mov ecx, dword [edx + STATE_CD6B8_W4]
    add ecx, dword [esi + STATE_CD6B8_W4]
    sar ecx, 1
    sub ecx, dword [eax + STATE_CD6B8_W4]
    mov ebx, dword [edx + STATE_CD6BC_W4]
    mov dword [esp + 0x2c], ebx
    mov ebx, dword [esi + STATE_CD6BC_W4]
    add dword [esp + 0x2c], ebx
    mov esi, dword [esp + 0x2c]
    sar esi, 1
    sub esi, dword [eax + STATE_CD6BC_W4]
    mov ebx, STATE_CD6B8_W4
    add ebx, edx
    mov dword [esp + 0x14], ebx
    add eax, strict dword STATE_CD6B8_W4
    test ecx, ecx
    je short .branch_a68
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12D7D
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x14]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    mov edx, ecx
    jmp short .branch_ab0
.branch_a68:
    test esi, esi
    je short .branch_aba
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12D7D
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x14]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    mov edx, esi
.branch_ab0:
    mov ebx, 4
    call FUNCTION_12D7D
.branch_aba:
    inc ebp
    cmp ebp, 2
    jl near .branch_83d
    mov eax, 0x4a
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
.branch_ad5:
    cmp dword [esp + 8], 0xd
    jne near .branch_b54
    xor ecx, ecx
    jmp short .branch_b49
.branch_ae4:
    lea eax, [ecx + ecx]
    mov dx, word [eax + STATE_63E0_W2]
    cmp dx, word [esp]
    jne short .branch_b48
    cmp word [eax + STATE_62D0_W2], 0
    jne short .branch_b38
    mov dx, word [eax + STATE_6250_W2]
    cmp dx, word [eax + STATE_6370_W2]
    jne short .branch_b2f
    mov dx, word [eax + STATE_6310_W2]
    mov word [eax + STATE_62D0_W2], dx
    mov eax, 0x16
    xor edx, edx
    mov ebx, 0xa
    call FUNCTION_582
    jmp short .branch_b48
.branch_b2f:
    mov dx, word [eax + STATE_6310_W2]
    jmp short .branch_b3f
.branch_b38:
    mov dx, word [eax + STATE_62D0_W2]
.branch_b3f:
    neg edx
    mov word [eax + STATE_62D0_W2], dx
.branch_b48:
    inc ecx
.branch_b49:
    movsx eax, word [STATE_B320_W2]
    cmp ecx, eax
    jl short .branch_ae4
.branch_b54:
    cmp dword [esp + 8], 0x10
    jne near .branch_f08
    mov word [esp + 4], 0xffff
    mov word [esp + 6], 0xffff
    movsx ecx, word [esp + 0x30]
    jmp short .branch_b99
.branch_b74:
    mov eax, ecx
    shl eax, 5
    cmp dword [eax + STATE_CD6D4_W4], 6
    jne short .branch_b98
    movsx eax, word [esp + 4]
    cmp eax, -1
    jne short .branch_b93
    mov word [esp + 4], cx
    jmp short .branch_b98
.branch_b93:
    mov word [esp + 6], cx
.branch_b98:
    inc ecx
.branch_b99:
    movsx eax, word [esp + 0x34]
    cmp ecx, eax
    jle short .branch_b74
    xor ebp, ebp
.branch_ba4:
    movsx esi, word [nosplit esp + ebp*2 + 4]
    mov eax, esi
    shl eax, 5
    movsx edx, word [eax + STATE_CD6C0_W4]
    shl edx, 5
    mov ebx, dword [eax + STATE_CD6B8_W4]
    add ebx, dword [edx + STATE_CD6B8_W4]
    sar ebx, 1
    cmp ebx, dword [esp + 0x24]
    jne near .branch_db4
    mov eax, dword [eax + STATE_CD6BC_W4]
    add eax, dword [edx + STATE_CD6BC_W4]
    sar eax, 1
    cmp eax, dword [esp + 0x28]
    jne near .branch_db4
    lea ecx, [esi - 1]
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_bf9
    movsx ecx, word [esp + 0x34]
.branch_bf9:
    lea edi, [byte ebp + ebp + 0]
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    shl ecx, 5
    mov dword [esp + 0x20], ecx
    mov ecx, dword [ecx + STATE_CD6B8_W4]
    sub ecx, dword [eax + STATE_CD6B8_W4]
    mov esi, dword [esp + 0x20]
    mov esi, dword [esi + STATE_CD6BC_W4]
    sub esi, dword [eax + STATE_CD6BC_W4]
    mov edx, STATE_CD6B8_W4
    add edx, dword [esp + 0x20]
    mov dword [esp + 0x10], edx
    mov ebx, STATE_CD6B8_W4
    add ebx, eax
    test ecx, ecx
    je near .branch_cf3
    movsx edx, word [eax + STATE_CD6C0_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CD6C0_W4]
    shl edx, 5
    movsx ecx, word [edx + STATE_CD6C0_W4]
    shl ecx, 5
    mov ecx, dword [ecx + STATE_CD6B8_W4]
    sub ecx, dword [edx + STATE_CD6B8_W4]
    mov edx, dword [eax + STATE_CD6B8_W4]
    add edx, ecx
    mov eax, ebx
    mov ebx, 4
    call FUNCTION_12D7D
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CD6B8_W4]
    add edx, ecx
    mov eax, dword [esp + 0x10]
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    add edx, ecx
    add eax, strict dword STATE_CD6B8_W4
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6B8_W4]
    add edx, ecx
    add eax, strict dword STATE_CD6B8_W4
    jmp near .branch_ef4
.branch_cf3:
    test esi, esi
    je near .branch_efe
    movsx edx, word [eax + STATE_CD6C0_W4]
    shl edx, 5
    movsx edx, word [edx + STATE_CD6C0_W4]
    shl edx, 5
    movsx esi, word [edx + STATE_CD6C0_W4]
    shl esi, 5
    mov esi, dword [esi + STATE_CD6BC_W4]
    sub esi, dword [edx + STATE_CD6BC_W4]
    mov edx, dword [eax + STATE_CD6BC_W4]
    add edx, esi
    lea eax, [ebx + 4]
    mov ebx, 4
    call FUNCTION_12D7D
    mov edx, dword [esp + 0x20]
    mov edx, dword [edx + STATE_CD6BC_W4]
    add edx, esi
    mov eax, dword [esp + 0x10]
    add eax, 4
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    add edx, esi
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    mov edx, dword [eax + STATE_CD6BC_W4]
    add edx, esi
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    jmp near .branch_ef4
.branch_db4:
    movsx ecx, word [nosplit esp + ebp*2 + 4]
    dec ecx
    movsx eax, word [esp + 0x30]
    cmp ecx, eax
    jge short .branch_dc8
    movsx ecx, word [esp + 0x34]
.branch_dc8:
    lea edi, [byte ebp + ebp + 0]
    movsx edx, word [esp + edi + 4]
    shl edx, 5
    mov eax, ecx
    shl eax, 5
    mov ecx, dword [eax + STATE_CD6B8_W4]
    sub ecx, dword [edx + STATE_CD6B8_W4]
    mov esi, dword [eax + STATE_CD6BC_W4]
    sub esi, dword [edx + STATE_CD6BC_W4]
    mov ebx, STATE_CD6B8_W4
    add ebx, eax
    mov dword [esp + 0x18], ebx
    mov eax, STATE_CD6B8_W4
    add eax, edx
    test ecx, ecx
    je short .branch_e76
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12D7D
    add ecx, dword [esp + 0x24]
    mov eax, dword [esp + 0x18]
    mov edx, ecx
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    mov edx, dword [esp + 0x24]
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    mov edx, ecx
    jmp near .branch_ef4
.branch_e76:
    test esi, esi
    je near .branch_efe
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12D7D
    add esi, dword [esp + 0x28]
    mov eax, dword [esp + 0x18]
    add eax, 4
    mov edx, esi
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    mov edx, dword [esp + 0x28]
    mov ebx, 4
    call FUNCTION_12D7D
    movsx eax, word [esp + edi + 4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    movsx eax, word [eax + STATE_CD6C0_W4]
    shl eax, 5
    add eax, strict dword STATE_CD6B8_W4
    add eax, 4
    mov edx, esi
.branch_ef4:
    mov ebx, 4
    call FUNCTION_12D7D
.branch_efe:
    inc ebp
    cmp ebp, 2
    jl near .branch_ba4
.branch_f08:
    add esp, 0x38
    jmp near FUNCTION_656B
    push ebx
    push edx
    movsx edx, ax
    mov eax, edx
    shl eax, 2
    add eax, edx
    mov eax, dword [eax*8 + STATE_9D6D8_W4]
    and eax, strict dword 0xffff
    cmp eax, 0xa
    jne short .branch_f3b
    mov eax, 0x5e
    xor edx, edx
    xor ebx, ebx
    call FUNCTION_582
.branch_f3b:
    pop edx
    pop ebx
    ret
%endif
