bits 32

; Palette I/O, picture loading, interface callbacks and early display control.
early_video_interface:
%if EDITION == 0
.branch_0:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    mov eax, 0x3c8
    xor edx, edx
    call FUNCTION_23642
    xor ebx, ebx
    mov esi, 0xff
.branch_19:
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv esi
    test edx, edx
    jne short .branch_34
    mov dx, 0x3da
.branch_2a:
    in al, dx
    test al, 8
    jne short .branch_2a
.branch_2f:
    in al, dx
    test al, 8
    je short .branch_2f
.branch_34:
    movzx edx, byte [ecx]
    inc ecx
    mov eax, 0x3c9
    call FUNCTION_23642
    inc ebx
    cmp ebx, strict dword 0x300
    jl short .branch_19
    mov eax, 0x3da
    call FUNCTION_23650
    mov eax, 0x3c0
    mov edx, 0x11
    call FUNCTION_23642
    mov eax, 0x3c0
    xor edx, edx
    call FUNCTION_23642
    mov eax, 0x3c0
    mov edx, 0x20
    call FUNCTION_23642
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov eax, 0x300
    call FUNCTION_23658
    mov edx, eax
    mov dword [STATE_8830_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_236C3
    mov eax, 0x300
    call FUNCTION_23658
    mov edx, eax
    mov dword [STATE_882C_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_236C3
    mov edx, dword [STATE_8840_W2]
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    test eax, eax
    jne short .branch_f3
    mov ecx, dword [STATE_8A5C_W2]
    mov eax, dword [STATE_882C_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_23862
    jmp short .branch_10e
.branch_f3:
    mov eax, 3
    int 0x10
    push strict dword 4
.branch_ff:
    call FUNCTION_239BE
    add esp, 4
    xor eax, eax
    jmp near FUNCTION_239E3
.branch_10e:
    mov edx, dword [STATE_8844_W2]
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    test eax, eax
    jne short .branch_142
    mov ecx, dword [STATE_8A5C_W2]
    mov eax, dword [STATE_8830_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_23862
    pop edx
    pop ecx
    pop ebx
    ret
.branch_142:
    mov eax, 3
    int 0x10
    push strict dword STATE_26_W2
    jmp short .branch_ff
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    push eax
    cmp dword [STATE_8A5C_W2], 0
    je near .branch_2a7
    mov eax, 0x300
    call FUNCTION_23658
    mov esi, eax
    mov ebp, eax
    xor edx, edx
    mov ebx, 0x300
    call FUNCTION_236C3
    mov eax, 0xfa00
    call FUNCTION_23658
    mov ecx, eax
    mov edi, eax
    xor edx, edx
    mov ebx, 0xfa00
    call FUNCTION_236C3
    mov dword [esp + 0x88], esi
    mov dword [esp + 0x84], ecx
    mov eax, dword [esp]
    mov edx, dword [eax*4 + STATE_8840_W2]
    sub edx, strict dword 0x300
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    mov ecx, dword [STATE_8A5C_W2]
    mov eax, esi
    mov edx, 1
    mov ebx, 0x300
    call FUNCTION_23862
    xor esi, esi
.branch_1e1:
    movzx edx, byte [esi + ebp]
    sar edx, 2
    and edx, 0x3f
    mov byte [esi + ebp], dl
    inc esi
    cmp esi, strict dword 0x300
    jl short .branch_1e1
    mov eax, ebp
    call .branch_0
    mov esi, 0xa0000
    mov ebp, dword [esp]
    shl ebp, 2
    mov edx, dword [ebp + STATE_883C_W2]
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    mov ecx, dword [STATE_8A5C_W2]
    lea eax, [esp + 4]
    mov edx, 1
    mov ebx, 0x80
    call FUNCTION_23862
    cmp eax, strict dword 0x80
    jne short .branch_28f
    mov eax, dword [ebp + STATE_8840_W2]
    sub eax, dword [ebp + STATE_883C_W2]
    lea edx, [eax - 0x380]
    mov ecx, dword [STATE_8A5C_W2]
    mov eax, edi
    mov ebx, 1
    call FUNCTION_23862
    xor eax, eax
.branch_261:
    mov bl, byte [edi]
    mov dl, bl
    and dl, 0xc0
    inc edi
    cmp dl, 0xc0
    jne short .branch_284
    mov dl, bl
    and dl, 0x3f
    mov bl, byte [edi]
    inc edi
.branch_276:
    mov dh, dl
    dec dl
    test dh, dh
    je short .branch_288
    mov byte [esi], bl
    inc esi
    inc eax
    jmp short .branch_276
.branch_284:
    mov byte [esi], bl
    inc esi
    inc eax
.branch_288:
    cmp eax, strict dword 0xfa00
    jl short .branch_261
.branch_28f:
    mov eax, dword [esp + 0x84]
    call FUNCTION_23A08
    mov eax, dword [esp + 0x88]
    call FUNCTION_23A08
.branch_2a7:
    add esp, strict dword 0x8c
    jmp near FUNCTION_BAFE
.branch_2b2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [STATE_8848_W2]
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    test eax, eax
    jne short .branch_316
    xor esi, esi
    jmp short .branch_30c
.branch_2d1:
    mov edx, dword [esi*4 + STATE_884C_W2]
    sub edx, dword [esi*4 + STATE_8848_W2]
    mov eax, edx
    call FUNCTION_23658
    mov ebx, eax
    mov edi, eax
    test eax, eax
    je short .branch_304
    add dword [STATE_1640_W2], edx
    mov ecx, dword [STATE_8A5C_W2]
    mov ebx, 1
    call FUNCTION_23862
.branch_304:
    mov dword [esi*4 + STATE_6C54_W2], edi
    inc esi
.branch_30c:
    cmp esi, dword [STATE_1650_W2]
    jl short .branch_2d1
    jmp short .branch_325
.branch_316:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_373B
.branch_325:
    mov dword [STATE_16B0_W2], 0x64
    jmp near FUNCTION_BAFF
.branch_334:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    movsx edx, ax
    shl edx, 2
    mov ecx, dword [edx + STATE_8840_W2]
    sub ecx, dword [edx + STATE_883C_W2]
    mov eax, ecx
    call FUNCTION_23658
    mov esi, eax
    mov edi, eax
    test eax, eax
    je short .branch_39e
    add dword [STATE_1640_W2], ecx
    mov edx, dword [edx + STATE_883C_W2]
    mov eax, dword [STATE_8A5C_W2]
    xor ebx, ebx
    call FUNCTION_236E1
    test eax, eax
    jne short .branch_38f
    mov ebp, dword [STATE_8A5C_W2]
    mov eax, esi
    mov edx, ecx
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_23862
    jmp short .branch_39e
.branch_38f:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_373B
.branch_39e:
    mov eax, edi
    jmp near FUNCTION_BAFE
    mov eax, dword [eax + 0xc]
    inc dword [eax]
    ret
    dec dword [eax*4 + STATE_6AC4_W2]
    ret
; Symbolic code-pointer dispatch table
    dd CODE_465_W2
    dd CODE_465_W2
    dd CODE_465_W2
    dd CODE_469_W2
    dd CODE_470_W2
    dd CODE_477_W2
.branch_3cb:
    push ecx
    push edx
    mov edx, eax
    cmp eax, 5
    ja short .branch_42f
    jmp dword cs:[eax*4 + CODE_43C_W2]
.branch_3dc:
    xor eax, eax
    jmp short .branch_3f3
.branch_3e0:
    mov eax, 1
    jmp short .branch_3f3
.branch_3e7:
    mov eax, 5
    jmp short .branch_3f3
.branch_3ee:
    mov eax, 6
.branch_3f3:
    mov word [STATE_167C_W2], 1
    call .branch_540
    mov eax, STATE_6AC4_W2
    xor edx, edx
    mov ecx, 0x64
    call FUNCTION_23A61
    mov eax, CODE_434_W2
    call FUNCTION_23F20
    movsx eax, word [STATE_1682_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    call FUNCTION_23F94
.branch_42f:
    pop edx
    pop ecx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_4E9_W2
    dd CODE_4E9_W2
    dd CODE_4E9_W2
    dd CODE_4ED_W2
    dd CODE_4F4_W2
    dd CODE_4FB_W2
    dd CODE_502_W2
    dd CODE_509_W2
.branch_453:
    cmp eax, 7
    ja short .branch_487
    jmp dword cs:[eax*4 + CODE_4BC_W2]
.branch_460:
    xor eax, eax
    jmp short .branch_488
.branch_464:
    mov eax, 1
    jmp short .branch_488
.branch_46b:
    mov eax, 2
    jmp short .branch_488
.branch_472:
    mov eax, 3
    jmp short .branch_488
.branch_479:
    mov eax, 4
    jmp short .branch_488
.branch_480:
    mov eax, 5
    jmp short .branch_488
.branch_487:
    ret
.branch_488:
    mov word [STATE_167E_W2], 1
    call .branch_5b5
    movsx eax, word [STATE_1680_W2]
    mov eax, dword [eax*4 + STATE_1654_W2]
    jmp near FUNCTION_246EC
    push edx
    cmp word [STATE_167C_W2], 0
    je short .branch_4d4
    call FUNCTION_24528
    mov edx, 0x63
.branch_4be:
    mov eax, dword [edx*4 + STATE_6C58_W2]
    call FUNCTION_23A08
    dec edx
    test edx, edx
    jge short .branch_4be
    call FUNCTION_23E98
.branch_4d4:
    cmp word [STATE_167E_W2], 0
    je short .branch_4ff
    call FUNCTION_2473C
    mov edx, 0x11
.branch_4e8:
    mov eax, dword [edx*4 + STATE_6A7C_W2]
    call FUNCTION_23A08
    dec edx
    cmp edx, 1
    jge short .branch_4e8
    call FUNCTION_24684
.branch_4ff:
    pop edx
    ret
    push ecx
    push esi
    push edi
    mov edi, edx
    mov ecx, ebx
    cmp word [STATE_167C_W2], 0
    je short .branch_53c
    mov esi, eax
    shl esi, 2
    cmp dword [esi + STATE_6C54_W2], 0
    je short .branch_53c
    push eax
    push 1
    mov eax, dword [esi + STATE_6C54_W2]
    xor edx, edx
    mov ebx, edi
    call FUNCTION_24250
    test eax, eax
    jle short .branch_53c
    inc dword [esi + STATE_6AC4_W2]
.branch_53c:
    pop edi
    pop esi
    pop ecx
    ret
.branch_540:
    push ebx
    push ecx
    sub esp, 0xc
    mov ebx, eax
    mov ecx, edx
    mov edx, esp
    call FUNCTION_23BCC
    test eax, eax
    je short .branch_565
    call FUNCTION_23AF8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_373B
.branch_565:
    cmp ecx, 1
    jg short .branch_57f
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, edx
    jmp short .branch_595
.branch_57f:
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, 0x10
.branch_595:
    call FUNCTION_23D98
    test eax, eax
    je short .branch_5af
    call FUNCTION_23AF8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_373B
.branch_5af:
    add esp, 0xc
    pop ecx
    pop ebx
    ret
.branch_5b5:
    push edx
    cmp eax, 3
    je short .branch_5c0
    cmp eax, 4
    jne short .branch_5c5
.branch_5c0:
    mov edx, 0x330
.branch_5c5:
    call FUNCTION_24620
    mov edx, eax
    test eax, eax
    je short .branch_5e8
    call FUNCTION_23E98
    mov eax, edx
    call FUNCTION_245B0
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_373B
.branch_5e8:
    pop edx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    xor esi, esi
    call FUNCTION_235C2
    call FUNCTION_15888
    mov word [STATE_1765_W2], 1
    cmp byte [STATE_8749_W2], 6
    je short .branch_61e
    movzx eax, byte [STATE_8749_W2]
    call .branch_3cb
    mov esi, 0x118000
.branch_61e:
    cmp byte [STATE_874A_W2], 8
    je short .branch_639
    movzx eax, byte [STATE_874A_W2]
    call .branch_453
    add esi, strict dword 0x2a800
.branch_639:
    add esi, strict dword 0x10000
    mov eax, CODE_42E_W2
    mov edx, 0x78
    mov ebx, 1
    mov ecx, STATE_8808_W2
    call FUNCTION_24D4B
    mov dword [STATE_16AC_W2], eax
    call FUNCTION_24EB2
    mov dword [STATE_8808_W2], 0
    mov edx, cs
    mov eax, CODE_24BCC_W4
    mov ebx, 0x78
    call FUNCTION_100CA
    call FUNCTION_235C2
    mov ecx, eax
    mov edx, eax
    call FUNCTION_235DB
    mov ebx, eax
    push eax
    push ecx
    push strict dword STATE_BD_W2
    call FUNCTION_239BE
    add esp, 0xc
    mov ecx, esi
    test esi, esi
    je short .branch_6aa
    cmp esi, ebx
    jle short .branch_6aa
    sub esi, ebx
    jmp short .branch_6ac
.branch_6aa:
    xor esi, esi
.branch_6ac:
    lea eax, [esi + 0x80000]
    cmp edx, eax
    jl short .branch_72a
    test esi, esi
    jle short .branch_6f3
    lea eax, [esi + 0x2000]
    call FUNCTION_235F0
    mov edi, eax
    test eax, eax
    jne short .branch_6da
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_373B
.branch_6da:
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_E3_W2
    call FUNCTION_239BE
    add esp, 0xc
.branch_6f3:
    mov eax, STATE_69EC_W2
    call FUNCTION_16527
    test esi, esi
    jle near .branch_844
    mov eax, edi
    call FUNCTION_2360C
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_105_W2
.branch_71d:
    call FUNCTION_239BE
    add esp, 0xc
    jmp near .branch_844
.branch_72a:
    cmp edx, strict dword 0x80000
    jl near .branch_7e0
    test esi, esi
    jle short .branch_773
    lea eax, [edx - 0x80000]
    call FUNCTION_235F0
    mov edi, eax
    test eax, eax
    jne short .branch_75a
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_373B
.branch_75a:
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_12D_W2
    call FUNCTION_239BE
    add esp, 0xc
.branch_773:
    mov eax, STATE_69EC_W2
    call FUNCTION_16527
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_14F_W2
    call FUNCTION_239BE
    add esp, 0xc
    test esi, esi
    jle near .branch_844
    mov eax, edi
    call FUNCTION_2360C
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_16D_W2
    call FUNCTION_239BE
    add esp, 0xc
    call FUNCTION_235C2
    mov edx, eax
    call FUNCTION_235DB
    add eax, edx
    cmp ecx, eax
    jle near .branch_844
    mov eax, 0x63
    mov edx, STATE_195_W2
    jmp short .branch_83f
.branch_7e0:
    cmp edx, strict dword 0x40000
    jl short .branch_835
    mov eax, STATE_69EC_W2
    call FUNCTION_16527
    call FUNCTION_235C2
    mov edx, eax
    call FUNCTION_235DB
    add eax, edx
    cmp ecx, eax
    jle short .branch_810
    mov eax, 0x63
    mov edx, STATE_1D7_W2
    jmp short .branch_81a
.branch_810:
    mov eax, 0x63
    mov edx, STATE_21F_W2
.branch_81a:
    call FUNCTION_373B
    call FUNCTION_235DB
    push eax
    call FUNCTION_235C2
    push eax
    push strict dword STATE_14F_W2
    jmp near .branch_71d
.branch_835:
    mov eax, 6
    mov edx, STATE_BC_W2
.branch_83f:
    call FUNCTION_373B
.branch_844:
    mov eax, 0x10000
    call FUNCTION_2361E
    mov esi, eax
    test eax, eax
    jne short .branch_863
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_373B
.branch_863:
    cmp byte [STATE_874A_W2], 8
    je short .branch_888
    xor edx, edx
.branch_86e:
    mov eax, 0x67
    add eax, edx
    cwde
    call .branch_334
    mov dword [edx*4 + STATE_6A80_W2], eax
    inc edx
    cmp edx, 0x11
    jl short .branch_86e
.branch_888:
    cmp byte [STATE_8749_W2], 6
    je short .branch_896
    call .branch_2b2
.branch_896:
    mov eax, esi
    call FUNCTION_23638
    jmp near FUNCTION_BAFF
%elif EDITION == 1
.branch_0:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    mov eax, 0x3c8
    xor edx, edx
    call FUNCTION_1B942
    xor ebx, ebx
    mov esi, 0xff
.branch_19:
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv esi
    test edx, edx
    jne short .branch_34
    mov dx, 0x3da
.branch_2a:
    in al, dx
    test al, 8
    jne short .branch_2a
.branch_2f:
    in al, dx
    test al, 8
    je short .branch_2f
.branch_34:
    movzx edx, byte [ecx]
    inc ecx
    mov eax, 0x3c9
    call FUNCTION_1B942
    inc ebx
    cmp ebx, strict dword 0x300
    jl short .branch_19
    mov eax, 0x3da
    call FUNCTION_1B950
    mov eax, 0x3c0
    mov edx, 0x11
    call FUNCTION_1B942
    mov eax, 0x3c0
    xor edx, edx
    call FUNCTION_1B942
    mov eax, 0x3c0
    mov edx, 0x20
    call FUNCTION_1B942
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov eax, 0x300
    call FUNCTION_1B958
    mov edx, eax
    mov dword [STATE_8EC8_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_1B9C3
    mov eax, 0x300
    call FUNCTION_1B958
    mov edx, eax
    mov dword [STATE_8EC4_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_1B9C3
    mov edx, dword [STATE_8ED8_W2]
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    test eax, eax
    jne short .branch_f3
    mov ecx, dword [STATE_90F4_W2]
    mov eax, dword [STATE_8EC4_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_1BB62
    jmp short .branch_10e
.branch_f3:
    mov eax, 3
    int 0x10
    push strict dword 4
.branch_ff:
    call FUNCTION_1BCBE
    add esp, 4
    xor eax, eax
    jmp near FUNCTION_1BCE3
.branch_10e:
    mov edx, dword [STATE_8EDC_W2]
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    test eax, eax
    jne short .branch_142
    mov ecx, dword [STATE_90F4_W2]
    mov eax, dword [STATE_8EC8_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_1BB62
    pop edx
    pop ecx
    pop ebx
    ret
.branch_142:
    mov eax, 3
    int 0x10
    push strict dword STATE_26_W2
    jmp short .branch_ff
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    push eax
    cmp dword [STATE_90F4_W2], 0
    je near .branch_2a7
    mov eax, 0x300
    call FUNCTION_1B958
    mov esi, eax
    mov ebp, eax
    xor edx, edx
    mov ebx, 0x300
    call FUNCTION_1B9C3
    mov eax, 0xfa00
    call FUNCTION_1B958
    mov ecx, eax
    mov edi, eax
    xor edx, edx
    mov ebx, 0xfa00
    call FUNCTION_1B9C3
    mov dword [esp + 0x88], esi
    mov dword [esp + 0x84], ecx
    mov eax, dword [esp]
    mov edx, dword [eax*4 + STATE_8ED8_W2]
    sub edx, strict dword 0x300
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    mov ecx, dword [STATE_90F4_W2]
    mov eax, esi
    mov edx, 1
    mov ebx, 0x300
    call FUNCTION_1BB62
    xor esi, esi
.branch_1e1:
    movzx edx, byte [esi + ebp]
    sar edx, 2
    and edx, 0x3f
    mov byte [esi + ebp], dl
    inc esi
    cmp esi, strict dword 0x300
    jl short .branch_1e1
    mov eax, ebp
    call .branch_0
    mov esi, 0xa0000
    mov ebp, dword [esp]
    shl ebp, 2
    mov edx, dword [ebp + STATE_8ED4_W2]
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    mov ecx, dword [STATE_90F4_W2]
    lea eax, [esp + 4]
    mov edx, 1
    mov ebx, 0x80
    call FUNCTION_1BB62
    cmp eax, strict dword 0x80
    jne short .branch_28f
    mov eax, dword [ebp + STATE_8ED8_W2]
    sub eax, dword [ebp + STATE_8ED4_W2]
    lea edx, [eax - 0x380]
    mov ecx, dword [STATE_90F4_W2]
    mov eax, edi
    mov ebx, 1
    call FUNCTION_1BB62
    xor eax, eax
.branch_261:
    mov bl, byte [edi]
    mov dl, bl
    and dl, 0xc0
    inc edi
    cmp dl, 0xc0
    jne short .branch_284
    mov dl, bl
    and dl, 0x3f
    mov bl, byte [edi]
    inc edi
.branch_276:
    mov dh, dl
    dec dl
    test dh, dh
    je short .branch_288
    mov byte [esi], bl
    inc esi
    inc eax
    jmp short .branch_276
.branch_284:
    mov byte [esi], bl
    inc esi
    inc eax
.branch_288:
    cmp eax, strict dword 0xfa00
    jl short .branch_261
.branch_28f:
    mov eax, dword [esp + 0x84]
    call FUNCTION_1BD08
    mov eax, dword [esp + 0x88]
    call FUNCTION_1BD08
.branch_2a7:
    add esp, strict dword 0x8c
    jmp near FUNCTION_657B
.branch_2b2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [STATE_8EE0_W2]
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    test eax, eax
    jne short .branch_316
    xor esi, esi
    jmp short .branch_30c
.branch_2d1:
    mov edx, dword [esi*4 + STATE_8EE4_W2]
    sub edx, dword [esi*4 + STATE_8EE0_W2]
    mov eax, edx
    call FUNCTION_1B958
    mov ebx, eax
    mov edi, eax
    test eax, eax
    je short .branch_304
    add dword [STATE_15B0_W2], edx
    mov ecx, dword [STATE_90F4_W2]
    mov ebx, 1
    call FUNCTION_1BB62
.branch_304:
    mov dword [esi*4 + STATE_72AC_W2], edi
    inc esi
.branch_30c:
    cmp esi, dword [STATE_15C0_W2]
    jl short .branch_2d1
    jmp short .branch_325
.branch_316:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_1ED9
.branch_325:
    mov dword [STATE_1620_W2], 0x64
    jmp near FUNCTION_657C
.branch_334:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    movsx edx, ax
    shl edx, 2
    mov ecx, dword [edx + STATE_8ED8_W2]
    sub ecx, dword [edx + STATE_8ED4_W2]
    mov eax, ecx
    call FUNCTION_1B958
    mov esi, eax
    mov edi, eax
    test eax, eax
    je short .branch_39e
    add dword [STATE_15B0_W2], ecx
    mov edx, dword [edx + STATE_8ED4_W2]
    mov eax, dword [STATE_90F4_W2]
    xor ebx, ebx
    call FUNCTION_1B9E1
    test eax, eax
    jne short .branch_38f
    mov ebp, dword [STATE_90F4_W2]
    mov eax, esi
    mov edx, ecx
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_1BB62
    jmp short .branch_39e
.branch_38f:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_1ED9
.branch_39e:
    mov eax, edi
    jmp near FUNCTION_657B
    mov eax, dword [eax + 0xc]
    inc dword [eax]
    ret
    dec dword [eax*4 + STATE_711C_W2]
    ret
; Symbolic code-pointer dispatch table
    dd CODE_45D_W2
    dd CODE_45D_W2
    dd CODE_45D_W2
    dd CODE_461_W2
    dd CODE_468_W2
    dd CODE_46F_W2
.branch_3cb:
    push ecx
    push edx
    mov edx, eax
    cmp eax, 5
    ja short .branch_42f
    jmp dword cs:[eax*4 + CODE_434_W2]
.branch_3dc:
    xor eax, eax
    jmp short .branch_3f3
.branch_3e0:
    mov eax, 1
    jmp short .branch_3f3
.branch_3e7:
    mov eax, 5
    jmp short .branch_3f3
.branch_3ee:
    mov eax, 6
.branch_3f3:
    mov word [STATE_15EC_W2], 1
    call .branch_540
    mov eax, STATE_711C_W2
    xor edx, edx
    mov ecx, 0x64
    call FUNCTION_1BD61
    mov eax, CODE_42C_W2
    call FUNCTION_1C220
    movsx eax, word [STATE_15F2_W2]
    mov eax, dword [eax*4 + STATE_15C4_W2]
    call FUNCTION_1C294
.branch_42f:
    pop edx
    pop ecx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_4E1_W2
    dd CODE_4E1_W2
    dd CODE_4E1_W2
    dd CODE_4E5_W2
    dd CODE_4EC_W2
    dd CODE_4F3_W2
    dd CODE_4FA_W2
    dd CODE_501_W2
.branch_453:
    cmp eax, 7
    ja short .branch_487
    jmp dword cs:[eax*4 + CODE_4B4_W2]
.branch_460:
    xor eax, eax
    jmp short .branch_488
.branch_464:
    mov eax, 1
    jmp short .branch_488
.branch_46b:
    mov eax, 2
    jmp short .branch_488
.branch_472:
    mov eax, 3
    jmp short .branch_488
.branch_479:
    mov eax, 4
    jmp short .branch_488
.branch_480:
    mov eax, 5
    jmp short .branch_488
.branch_487:
    ret
.branch_488:
    mov word [STATE_15EE_W2], 1
    call .branch_5b5
    movsx eax, word [STATE_15F0_W2]
    mov eax, dword [eax*4 + STATE_15C4_W2]
    jmp near FUNCTION_1C9EC
    push edx
    cmp word [STATE_15EC_W2], 0
    je short .branch_4d4
    call FUNCTION_1C828
    mov edx, 0x63
.branch_4be:
    mov eax, dword [edx*4 + STATE_72B0_W2]
    call FUNCTION_1BD08
    dec edx
    test edx, edx
    jge short .branch_4be
    call FUNCTION_1C198
.branch_4d4:
    cmp word [STATE_15EE_W2], 0
    je short .branch_4ff
    call FUNCTION_1CA3C
    mov edx, 0x11
.branch_4e8:
    mov eax, dword [edx*4 + STATE_70D4_W2]
    call FUNCTION_1BD08
    dec edx
    cmp edx, 1
    jge short .branch_4e8
    call FUNCTION_1C984
.branch_4ff:
    pop edx
    ret
    push ecx
    push esi
    push edi
    mov edi, edx
    mov ecx, ebx
    cmp word [STATE_15EC_W2], 0
    je short .branch_53c
    mov esi, eax
    shl esi, 2
    cmp dword [esi + STATE_72AC_W2], 0
    je short .branch_53c
    push eax
    push 1
    mov eax, dword [esi + STATE_72AC_W2]
    xor edx, edx
    mov ebx, edi
    call FUNCTION_1C550
    test eax, eax
    jle short .branch_53c
    inc dword [esi + STATE_711C_W2]
.branch_53c:
    pop edi
    pop esi
    pop ecx
    ret
.branch_540:
    push ebx
    push ecx
    sub esp, 0xc
    mov ebx, eax
    mov ecx, edx
    mov edx, esp
    call FUNCTION_1BECC
    test eax, eax
    je short .branch_565
    call FUNCTION_1BDF8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1ED9
.branch_565:
    cmp ecx, 1
    jg short .branch_57f
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, edx
    jmp short .branch_595
.branch_57f:
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, 0x10
.branch_595:
    call FUNCTION_1C098
    test eax, eax
    je short .branch_5af
    call FUNCTION_1BDF8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1ED9
.branch_5af:
    add esp, 0xc
    pop ecx
    pop ebx
    ret
.branch_5b5:
    push edx
    cmp eax, 3
    je short .branch_5c0
    cmp eax, 4
    jne short .branch_5c5
.branch_5c0:
    mov edx, 0x330
.branch_5c5:
    call FUNCTION_1C920
    mov edx, eax
    test eax, eax
    je short .branch_5e8
    call FUNCTION_1C198
    mov eax, edx
    call FUNCTION_1C8B0
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1ED9
.branch_5e8:
    pop edx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    xor esi, esi
    call FUNCTION_1B8C2
    call FUNCTION_DB89
    mov word [STATE_16D5_W2], 1
    cmp byte [STATE_8DD5_W2], 6
    je short .branch_61e
    movzx eax, byte [STATE_8DD5_W2]
    call .branch_3cb
    mov esi, 0x118000
.branch_61e:
    cmp byte [STATE_8DD6_W2], 8
    je short .branch_639
    movzx eax, byte [STATE_8DD6_W2]
    call .branch_453
    add esi, strict dword 0x2a800
.branch_639:
    add esi, strict dword 0x10000
    mov eax, CODE_426_W2
    mov edx, 0x78
    mov ebx, 1
    mov ecx, STATE_8EA0_W2
    call FUNCTION_1D04B
    mov dword [STATE_161C_W2], eax
    call FUNCTION_1D1B2
    mov dword [STATE_8EA0_W2], 0
    mov edx, cs
    mov eax, CODE_1CECC_W4
    mov ebx, 0x78
    call FUNCTION_83CB
    call FUNCTION_1B8C2
    mov ecx, eax
    mov edx, eax
    call FUNCTION_1B8DB
    mov ebx, eax
    push eax
    push ecx
    push strict dword STATE_BD_W2
    call FUNCTION_1BCBE
    add esp, 0xc
    mov ecx, esi
    test esi, esi
    je short .branch_6aa
    cmp esi, ebx
    jle short .branch_6aa
    sub esi, ebx
    jmp short .branch_6ac
.branch_6aa:
    xor esi, esi
.branch_6ac:
    lea eax, [esi + 0x80000]
    cmp edx, eax
    jl short .branch_72a
    test esi, esi
    jle short .branch_6f3
    lea eax, [esi + 0x2000]
    call FUNCTION_1B8F0
    mov edi, eax
    test eax, eax
    jne short .branch_6da
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1ED9
.branch_6da:
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_E3_W2
    call FUNCTION_1BCBE
    add esp, 0xc
.branch_6f3:
    mov eax, STATE_7044_W2
    call FUNCTION_E828
    test esi, esi
    jle near .branch_844
    mov eax, edi
    call FUNCTION_1B90C
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_105_W2
.branch_71d:
    call FUNCTION_1BCBE
    add esp, 0xc
    jmp near .branch_844
.branch_72a:
    cmp edx, strict dword 0x80000
    jl near .branch_7e0
    test esi, esi
    jle short .branch_773
    lea eax, [edx - 0x80000]
    call FUNCTION_1B8F0
    mov edi, eax
    test eax, eax
    jne short .branch_75a
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1ED9
.branch_75a:
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_12D_W2
    call FUNCTION_1BCBE
    add esp, 0xc
.branch_773:
    mov eax, STATE_7044_W2
    call FUNCTION_E828
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_14F_W2
    call FUNCTION_1BCBE
    add esp, 0xc
    test esi, esi
    jle near .branch_844
    mov eax, edi
    call FUNCTION_1B90C
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_16D_W2
    call FUNCTION_1BCBE
    add esp, 0xc
    call FUNCTION_1B8C2
    mov edx, eax
    call FUNCTION_1B8DB
    add eax, edx
    cmp ecx, eax
    jle near .branch_844
    mov eax, 0x63
    mov edx, STATE_195_W2
    jmp short .branch_83f
.branch_7e0:
    cmp edx, strict dword 0x40000
    jl short .branch_835
    mov eax, STATE_7044_W2
    call FUNCTION_E828
    call FUNCTION_1B8C2
    mov edx, eax
    call FUNCTION_1B8DB
    add eax, edx
    cmp ecx, eax
    jle short .branch_810
    mov eax, 0x63
    mov edx, STATE_1D7_W2
    jmp short .branch_81a
.branch_810:
    mov eax, 0x63
    mov edx, STATE_21F_W2
.branch_81a:
    call FUNCTION_1ED9
    call FUNCTION_1B8DB
    push eax
    call FUNCTION_1B8C2
    push eax
    push strict dword STATE_14F_W2
    jmp near .branch_71d
.branch_835:
    mov eax, 6
    mov edx, STATE_BC_W2
.branch_83f:
    call FUNCTION_1ED9
.branch_844:
    mov eax, 0x10000
    call FUNCTION_1B91E
    mov esi, eax
    test eax, eax
    jne short .branch_863
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1ED9
.branch_863:
    cmp byte [STATE_8DD6_W2], 8
    je short .branch_888
    xor edx, edx
.branch_86e:
    mov eax, 0x67
    add eax, edx
    cwde
    call .branch_334
    mov dword [edx*4 + STATE_70D8_W2], eax
    inc edx
    cmp edx, 0x11
    jl short .branch_86e
.branch_888:
    cmp byte [STATE_8DD5_W2], 6
    je short .branch_896
    call .branch_2b2
.branch_896:
    mov eax, esi
    call FUNCTION_1B938
    jmp near FUNCTION_657C
    push ebx
    push ecx
    push edx
    cmp ax, word [STATE_17A8_W2]
    jne near .branch_983
    cwde
    cmp byte [eax + STATE_911A_W2], 3
    jne near .branch_983
    cmp word [nosplit eax*2 + STATE_8DA4_W2], strict word 0x140
    jg near .branch_983
    movsx eax, word [STATE_15F2_W2]
    push eax
    movsx eax, word [STATE_15F0_W2]
    push eax
    push dword [STATE_8EB4_W2]
    push dword [STATE_8EC0_W2]
    movsx eax, word [STATE_15EE_W2]
    push eax
    movsx eax, word [STATE_15EC_W2]
    push eax
    push strict dword STATE_251_W2
    push strict dword STATE_6FE4_W2
    call FUNCTION_1D21B
    add esp, 0x20
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xaa
    mov ebx, STATE_6FE4_W2
    mov ecx, 0x274
    call FUNCTION_F6DF
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xb4
    mov ebx, STATE_6FE4_W2
    mov ecx, 0x274
    call FUNCTION_F6DF
    push dword [STATE_15B0_W2]
    push dword [STATE_15BC_W2]
    push dword [STATE_15B8_W2]
    push strict dword STATE_273_W2
    push strict dword STATE_6FE4_W2
    call FUNCTION_1D21B
    add esp, 0x14
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xbe
    mov ebx, STATE_6FE4_W2
    mov ecx, 0x274
    call FUNCTION_F6DF
.branch_983:
    pop edx
    pop ecx
    pop ebx
    ret
%elif EDITION == 2
.branch_0:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    mov eax, 0x3c8
    xor edx, edx
    call FUNCTION_234D2
    xor ebx, ebx
    mov esi, 0xff
.branch_19:
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv esi
    test edx, edx
    jne short .branch_34
    mov dx, 0x3da
.branch_2a:
    in al, dx
    test al, 8
    jne short .branch_2a
.branch_2f:
    in al, dx
    test al, 8
    je short .branch_2f
.branch_34:
    movzx edx, byte [ecx]
    inc ecx
    mov eax, 0x3c9
    call FUNCTION_234D2
    inc ebx
    cmp ebx, strict dword 0x300
    jl short .branch_19
    mov eax, 0x3da
    call FUNCTION_234E0
    mov eax, 0x3c0
    mov edx, 0x11
    call FUNCTION_234D2
    mov eax, 0x3c0
    xor edx, edx
    call FUNCTION_234D2
    mov eax, 0x3c0
    mov edx, 0x20
    call FUNCTION_234D2
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov eax, 0x300
    call FUNCTION_234E8
    mov edx, eax
    mov dword [STATE_AF38_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_23553
    mov eax, 0x300
    call FUNCTION_234E8
    mov edx, eax
    mov dword [STATE_AF34_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_23553
    mov edx, dword [STATE_AF48_W2]
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    test eax, eax
    jne short .branch_f3
    mov ecx, dword [STATE_B164_W2]
    mov eax, dword [STATE_AF34_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_236F2
    jmp short .branch_10e
.branch_f3:
    mov eax, 3
    int 0x10
    push strict dword 4
.branch_ff:
    call FUNCTION_2384E
    add esp, 4
    xor eax, eax
    jmp near FUNCTION_23873
.branch_10e:
    mov edx, dword [STATE_AF4C_W2]
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    test eax, eax
    jne short .branch_142
    mov ecx, dword [STATE_B164_W2]
    mov eax, dword [STATE_AF38_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_236F2
    pop edx
    pop ecx
    pop ebx
    ret
.branch_142:
    mov eax, 3
    int 0x10
    push strict dword STATE_26_W2
    jmp short .branch_ff
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    push eax
    cmp dword [STATE_B164_W2], 0
    je near .branch_2a7
    mov eax, 0x300
    call FUNCTION_234E8
    mov esi, eax
    mov ebp, eax
    xor edx, edx
    mov ebx, 0x300
    call FUNCTION_23553
    mov eax, 0xfa00
    call FUNCTION_234E8
    mov ecx, eax
    mov edi, eax
    xor edx, edx
    mov ebx, 0xfa00
    call FUNCTION_23553
    mov dword [esp + 0x88], esi
    mov dword [esp + 0x84], ecx
    mov eax, dword [esp]
    mov edx, dword [eax*4 + STATE_AF48_W2]
    sub edx, strict dword 0x300
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    mov ecx, dword [STATE_B164_W2]
    mov eax, esi
    mov edx, 1
    mov ebx, 0x300
    call FUNCTION_236F2
    xor esi, esi
.branch_1e1:
    movzx edx, byte [esi + ebp]
    sar edx, 2
    and edx, 0x3f
    mov byte [esi + ebp], dl
    inc esi
    cmp esi, strict dword 0x300
    jl short .branch_1e1
    mov eax, ebp
    call .branch_0
    mov esi, 0xa0000
    mov ebp, dword [esp]
    shl ebp, 2
    mov edx, dword [ebp + STATE_AF44_W2]
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    mov ecx, dword [STATE_B164_W2]
    lea eax, [esp + 4]
    mov edx, 1
    mov ebx, 0x80
    call FUNCTION_236F2
    cmp eax, strict dword 0x80
    jne short .branch_28f
    mov eax, dword [ebp + STATE_AF48_W2]
    sub eax, dword [ebp + STATE_AF44_W2]
    lea edx, [eax - 0x380]
    mov ecx, dword [STATE_B164_W2]
    mov eax, edi
    mov ebx, 1
    call FUNCTION_236F2
    xor eax, eax
.branch_261:
    mov bl, byte [edi]
    mov dl, bl
    and dl, 0xc0
    inc edi
    cmp dl, 0xc0
    jne short .branch_284
    mov dl, bl
    and dl, 0x3f
    mov bl, byte [edi]
    inc edi
.branch_276:
    mov dh, dl
    dec dl
    test dh, dh
    je short .branch_288
    mov byte [esi], bl
    inc esi
    inc eax
    jmp short .branch_276
.branch_284:
    mov byte [esi], bl
    inc esi
    inc eax
.branch_288:
    cmp eax, strict dword 0xfa00
    jl short .branch_261
.branch_28f:
    mov eax, dword [esp + 0x84]
    call FUNCTION_23898
    mov eax, dword [esp + 0x88]
    call FUNCTION_23898
.branch_2a7:
    add esp, strict dword 0x8c
    jmp near FUNCTION_B97E
.branch_2b2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [STATE_AF50_W2]
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    test eax, eax
    jne short .branch_316
    xor esi, esi
    jmp short .branch_30c
.branch_2d1:
    mov edx, dword [esi*4 + STATE_AF54_W2]
    sub edx, dword [esi*4 + STATE_AF50_W2]
    mov eax, edx
    call FUNCTION_234E8
    mov ebx, eax
    mov edi, eax
    test eax, eax
    je short .branch_304
    add dword [STATE_1400_W2], edx
    mov ecx, dword [STATE_B164_W2]
    mov ebx, 1
    call FUNCTION_236F2
.branch_304:
    mov dword [esi*4 + STATE_9344_W2], edi
    inc esi
.branch_30c:
    cmp esi, dword [STATE_1410_W2]
    jl short .branch_2d1
    jmp short .branch_325
.branch_316:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_36B2
.branch_325:
    mov dword [STATE_1470_W2], 0x64
    jmp near FUNCTION_B97F
.branch_334:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    movsx edx, ax
    shl edx, 2
    mov ecx, dword [edx + STATE_AF48_W2]
    sub ecx, dword [edx + STATE_AF44_W2]
    mov eax, ecx
    call FUNCTION_234E8
    mov esi, eax
    mov edi, eax
    test eax, eax
    je short .branch_39e
    add dword [STATE_1400_W2], ecx
    mov edx, dword [edx + STATE_AF44_W2]
    mov eax, dword [STATE_B164_W2]
    xor ebx, ebx
    call FUNCTION_23571
    test eax, eax
    jne short .branch_38f
    mov ebp, dword [STATE_B164_W2]
    mov eax, esi
    mov edx, ecx
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_236F2
    jmp short .branch_39e
.branch_38f:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_36B2
.branch_39e:
    mov eax, edi
    jmp near FUNCTION_B97E
    mov eax, dword [eax + 0xc]
    inc dword [eax]
    ret
    dec dword [eax*4 + STATE_91B4_W2]
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_415_W2
    dd CODE_415_W2
    dd CODE_415_W2
    dd CODE_419_W2
    dd CODE_420_W2
    dd CODE_427_W2
.branch_3cc:
    push ecx
    push edx
    mov edx, eax
    cmp eax, 5
    ja short .branch_430
    jmp dword cs:[eax*4 + CODE_3EC_W2]
.branch_3dd:
    xor eax, eax
    jmp short .branch_3f4
.branch_3e1:
    mov eax, 1
    jmp short .branch_3f4
.branch_3e8:
    mov eax, 5
    jmp short .branch_3f4
.branch_3ef:
    mov eax, 6
.branch_3f4:
    mov word [STATE_143C_W2], 1
    call .branch_541
    mov eax, STATE_91B4_W2
    xor edx, edx
    mov ecx, 0x64
    call FUNCTION_238F1
    mov eax, CODE_3E3_W2
    call FUNCTION_23DB0
    movsx eax, word [STATE_1442_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    call FUNCTION_23E24
.branch_430:
    pop edx
    pop ecx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_499_W2
    dd CODE_499_W2
    dd CODE_499_W2
    dd CODE_49D_W2
    dd CODE_4A4_W2
    dd CODE_4AB_W2
    dd CODE_4B2_W2
    dd CODE_4B9_W2
.branch_454:
    cmp eax, 7
    ja short .branch_488
    jmp dword cs:[eax*4 + CODE_46C_W2]
.branch_461:
    xor eax, eax
    jmp short .branch_489
.branch_465:
    mov eax, 1
    jmp short .branch_489
.branch_46c:
    mov eax, 2
    jmp short .branch_489
.branch_473:
    mov eax, 3
    jmp short .branch_489
.branch_47a:
    mov eax, 4
    jmp short .branch_489
.branch_481:
    mov eax, 5
    jmp short .branch_489
.branch_488:
    ret
.branch_489:
    mov word [STATE_143E_W2], 1
    call .branch_5b6
    movsx eax, word [STATE_1440_W2]
    mov eax, dword [eax*4 + STATE_1414_W2]
    jmp near FUNCTION_2457C
    push edx
    cmp word [STATE_143C_W2], 0
    je short .branch_4d5
    call FUNCTION_243B8
    mov edx, 0x63
.branch_4bf:
    mov eax, dword [edx*4 + STATE_9348_W2]
    call FUNCTION_23898
    dec edx
    test edx, edx
    jge short .branch_4bf
    call FUNCTION_23D28
.branch_4d5:
    cmp word [STATE_143E_W2], 0
    je short .branch_500
    call FUNCTION_245CC
    mov edx, 0x11
.branch_4e9:
    mov eax, dword [edx*4 + STATE_916C_W2]
    call FUNCTION_23898
    dec edx
    cmp edx, 1
    jge short .branch_4e9
    call FUNCTION_24514
.branch_500:
    pop edx
    ret
    push ecx
    push esi
    push edi
    mov edi, edx
    mov ecx, ebx
    cmp word [STATE_143C_W2], 0
    je short .branch_53d
    mov esi, eax
    shl esi, 2
    cmp dword [esi + STATE_9344_W2], 0
    je short .branch_53d
    push eax
    push 1
    mov eax, dword [esi + STATE_9344_W2]
    xor edx, edx
    mov ebx, edi
    call FUNCTION_240E0
    test eax, eax
    jle short .branch_53d
    inc dword [esi + STATE_91B4_W2]
.branch_53d:
    pop edi
    pop esi
    pop ecx
    ret
.branch_541:
    push ebx
    push ecx
    sub esp, 0xc
    mov ebx, eax
    mov ecx, edx
    mov edx, esp
    call FUNCTION_23A5C
    test eax, eax
    je short .branch_566
    call FUNCTION_23988
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_36B2
.branch_566:
    cmp ecx, 1
    jg short .branch_580
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, edx
    jmp short .branch_596
.branch_580:
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, 0x10
.branch_596:
    call FUNCTION_23C28
    test eax, eax
    je short .branch_5b0
    call FUNCTION_23988
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_36B2
.branch_5b0:
    add esp, 0xc
    pop ecx
    pop ebx
    ret
.branch_5b6:
    push edx
    cmp eax, 3
    je short .branch_5c1
    cmp eax, 4
    jne short .branch_5c6
.branch_5c1:
    mov edx, 0x330
.branch_5c6:
    call FUNCTION_244B0
    mov edx, eax
    test eax, eax
    je short .branch_5e9
    call FUNCTION_23D28
    mov eax, edx
    call FUNCTION_24440
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_36B2
.branch_5e9:
    pop edx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    xor esi, esi
    call FUNCTION_23452
    call FUNCTION_1572B
    mov word [STATE_1527_W2], 1
    cmp byte [STATE_AE51_W2], 6
    je short .branch_61f
    movzx eax, byte [STATE_AE51_W2]
    call .branch_3cc
    mov esi, 0x118000
.branch_61f:
    cmp byte [STATE_AE52_W2], 8
    je short .branch_63a
    movzx eax, byte [STATE_AE52_W2]
    call .branch_454
    add esi, strict dword 0x2a800
.branch_63a:
    add esi, strict dword 0x10000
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
    call FUNCTION_23452
    mov edx, eax
    call FUNCTION_2346B
    mov ebx, esi
    test esi, esi
    je short .branch_698
    cmp esi, eax
    jle short .branch_698
    sub esi, eax
    jmp short .branch_69a
.branch_698:
    xor esi, esi
.branch_69a:
    lea eax, [esi + 0x80000]
    cmp edx, eax
    jl short .branch_6e6
    test esi, esi
    jle short .branch_6c8
    lea eax, [esi + 0x2000]
    call FUNCTION_23480
    mov edi, eax
    test eax, eax
    jne short .branch_6c8
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_36B2
.branch_6c8:
    mov eax, STATE_90E4_W2
    call FUNCTION_163CA
    test esi, esi
    jle near .branch_794
    mov eax, edi
    call FUNCTION_2349C
    jmp near .branch_794
.branch_6e6:
    cmp edx, strict dword 0x80000
    jl short .branch_749
    test esi, esi
    jle short .branch_712
    lea eax, [edx - 0x80000]
    call FUNCTION_23480
    mov edi, eax
    test eax, eax
    jne short .branch_712
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_36B2
.branch_712:
    mov eax, STATE_90E4_W2
    call FUNCTION_163CA
    test esi, esi
    jle near .branch_794
    mov eax, edi
    call FUNCTION_2349C
    call FUNCTION_23452
    mov edx, eax
    call FUNCTION_2346B
    add eax, edx
    cmp ebx, eax
    jle short .branch_794
    mov eax, 0x63
    mov edx, STATE_BD_W2
    jmp short .branch_78f
.branch_749:
    cmp edx, strict dword 0x40000
    jl short .branch_785
    mov eax, STATE_90E4_W2
    call FUNCTION_163CA
    call FUNCTION_23452
    mov edx, eax
    call FUNCTION_2346B
    add eax, edx
    cmp ebx, eax
    jle short .branch_779
    mov eax, 0x63
    mov edx, STATE_FF_W2
    jmp short .branch_78f
.branch_779:
    mov eax, 0x63
    mov edx, STATE_147_W2
    jmp short .branch_78f
.branch_785:
    mov eax, 6
    mov edx, STATE_BC_W2
.branch_78f:
    call FUNCTION_36B2
.branch_794:
    mov eax, 0x10000
    call FUNCTION_234AE
    mov esi, eax
    test eax, eax
    jne short .branch_7b3
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_36B2
.branch_7b3:
    cmp word [STATE_143E_W2], 0
    je short .branch_7e2
    cmp byte [STATE_AE52_W2], 8
    je short .branch_7e2
    xor edx, edx
.branch_7c8:
    mov eax, 0x67
    add eax, edx
    cwde
    call .branch_334
    mov dword [edx*4 + STATE_9170_W2], eax
    inc edx
    cmp edx, 0x11
    jl short .branch_7c8
.branch_7e2:
    cmp word [STATE_143C_W2], 0
    je short .branch_7fa
    cmp byte [STATE_AE51_W2], 6
    je short .branch_7fa
    call .branch_2b2
.branch_7fa:
    mov eax, esi
    call FUNCTION_234C8
    jmp near FUNCTION_B97F
%elif EDITION == 3
.branch_0:
    push ebx
    push ecx
    push edx
    push esi
    mov ecx, eax
    mov eax, 0x3c8
    xor edx, edx
    call FUNCTION_1B8F2
    xor ebx, ebx
    mov esi, 0xff
.branch_19:
    mov eax, ebx
    mov edx, ebx
    sar edx, 0x1f
    idiv esi
    test edx, edx
    jne short .branch_34
    mov dx, 0x3da
.branch_2a:
    in al, dx
    test al, 8
    jne short .branch_2a
.branch_2f:
    in al, dx
    test al, 8
    je short .branch_2f
.branch_34:
    movzx edx, byte [ecx]
    inc ecx
    mov eax, 0x3c9
    call FUNCTION_1B8F2
    inc ebx
    cmp ebx, strict dword 0x300
    jl short .branch_19
    mov eax, 0x3da
    call FUNCTION_1B900
    mov eax, 0x3c0
    mov edx, 0x11
    call FUNCTION_1B8F2
    mov eax, 0x3c0
    xor edx, edx
    call FUNCTION_1B8F2
    mov eax, 0x3c0
    mov edx, 0x20
    call FUNCTION_1B8F2
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    mov eax, 0x300
    call FUNCTION_1B908
    mov edx, eax
    mov dword [STATE_B0E0_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_1B973
    mov eax, 0x300
    call FUNCTION_1B908
    mov edx, eax
    mov dword [STATE_B0DC_W2], eax
    xor edx, eax
    mov ebx, 0x300
    call FUNCTION_1B973
    mov edx, dword [STATE_B0F0_W2]
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    test eax, eax
    jne short .branch_f3
    mov ecx, dword [STATE_B30C_W2]
    mov eax, dword [STATE_B0DC_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_1BB12
    jmp short .branch_10e
.branch_f3:
    mov eax, 3
    int 0x10
    push strict dword 4
.branch_ff:
    call FUNCTION_1BC6E
    add esp, 4
    xor eax, eax
    jmp near FUNCTION_1BC93
.branch_10e:
    mov edx, dword [STATE_B0F4_W2]
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    test eax, eax
    jne short .branch_142
    mov ecx, dword [STATE_B30C_W2]
    mov eax, dword [STATE_B0E0_W2]
    mov edx, 0x300
    mov ebx, 1
    call FUNCTION_1BB12
    pop edx
    pop ecx
    pop ebx
    ret
.branch_142:
    mov eax, 3
    int 0x10
    push strict dword STATE_26_W2
    jmp short .branch_ff
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x88
    push eax
    cmp dword [STATE_B30C_W2], 0
    je near .branch_2a7
    mov eax, 0x300
    call FUNCTION_1B908
    mov esi, eax
    mov ebp, eax
    xor edx, edx
    mov ebx, 0x300
    call FUNCTION_1B973
    mov eax, 0xfa00
    call FUNCTION_1B908
    mov ecx, eax
    mov edi, eax
    xor edx, edx
    mov ebx, 0xfa00
    call FUNCTION_1B973
    mov dword [esp + 0x88], esi
    mov dword [esp + 0x84], ecx
    mov eax, dword [esp]
    mov edx, dword [eax*4 + STATE_B0F0_W2]
    sub edx, strict dword 0x300
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    mov ecx, dword [STATE_B30C_W2]
    mov eax, esi
    mov edx, 1
    mov ebx, 0x300
    call FUNCTION_1BB12
    xor esi, esi
.branch_1e1:
    movzx edx, byte [esi + ebp]
    sar edx, 2
    and edx, 0x3f
    mov byte [esi + ebp], dl
    inc esi
    cmp esi, strict dword 0x300
    jl short .branch_1e1
    mov eax, ebp
    call .branch_0
    mov esi, 0xa0000
    mov ebp, dword [esp]
    shl ebp, 2
    mov edx, dword [ebp + STATE_B0EC_W2]
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    mov ecx, dword [STATE_B30C_W2]
    lea eax, [esp + 4]
    mov edx, 1
    mov ebx, 0x80
    call FUNCTION_1BB12
    cmp eax, strict dword 0x80
    jne short .branch_28f
    mov eax, dword [ebp + STATE_B0F0_W2]
    sub eax, dword [ebp + STATE_B0EC_W2]
    lea edx, [eax - 0x380]
    mov ecx, dword [STATE_B30C_W2]
    mov eax, edi
    mov ebx, 1
    call FUNCTION_1BB12
    xor eax, eax
.branch_261:
    mov bl, byte [edi]
    mov dl, bl
    and dl, 0xc0
    inc edi
    cmp dl, 0xc0
    jne short .branch_284
    mov dl, bl
    and dl, 0x3f
    mov bl, byte [edi]
    inc edi
.branch_276:
    mov dh, dl
    dec dl
    test dh, dh
    je short .branch_288
    mov byte [esi], bl
    inc esi
    inc eax
    jmp short .branch_276
.branch_284:
    mov byte [esi], bl
    inc esi
    inc eax
.branch_288:
    cmp eax, strict dword 0xfa00
    jl short .branch_261
.branch_28f:
    mov eax, dword [esp + 0x84]
    call FUNCTION_1BCB8
    mov eax, dword [esp + 0x88]
    call FUNCTION_1BCB8
.branch_2a7:
    add esp, strict dword 0x8c
    jmp near FUNCTION_656B
.branch_2b2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [STATE_B0F8_W2]
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    test eax, eax
    jne short .branch_316
    xor esi, esi
    jmp short .branch_30c
.branch_2d1:
    mov edx, dword [esi*4 + STATE_B0FC_W2]
    sub edx, dword [esi*4 + STATE_B0F8_W2]
    mov eax, edx
    call FUNCTION_1B908
    mov ebx, eax
    mov edi, eax
    test eax, eax
    je short .branch_304
    add dword [STATE_14BC_W2], edx
    mov ecx, dword [STATE_B30C_W2]
    mov ebx, 1
    call FUNCTION_1BB12
.branch_304:
    mov dword [esi*4 + STATE_94A8_W2], edi
    inc esi
.branch_30c:
    cmp esi, dword [STATE_14CC_W2]
    jl short .branch_2d1
    jmp short .branch_325
.branch_316:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_1E80
.branch_325:
    mov dword [STATE_152C_W2], 0x64
    jmp near FUNCTION_656C
.branch_334:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    movsx edx, ax
    shl edx, 2
    mov ecx, dword [edx + STATE_B0F0_W2]
    sub ecx, dword [edx + STATE_B0EC_W2]
    mov eax, ecx
    call FUNCTION_1B908
    mov esi, eax
    mov edi, eax
    test eax, eax
    je short .branch_39e
    add dword [STATE_14BC_W2], ecx
    mov edx, dword [edx + STATE_B0EC_W2]
    mov eax, dword [STATE_B30C_W2]
    xor ebx, ebx
    call FUNCTION_1B991
    test eax, eax
    jne short .branch_38f
    mov ebp, dword [STATE_B30C_W2]
    mov eax, esi
    mov edx, ecx
    mov ebx, 1
    mov ecx, ebp
    call FUNCTION_1BB12
    jmp short .branch_39e
.branch_38f:
    mov eax, 3
    mov edx, STATE_BC_W2
    call FUNCTION_1E80
.branch_39e:
    mov eax, edi
    jmp near FUNCTION_656B
    mov eax, dword [eax + 0xc]
    inc dword [eax]
    ret
    dec dword [eax*4 + STATE_9318_W2]
    ret
; Symbolic code-pointer dispatch table
    dd CODE_45D_W2
    dd CODE_45D_W2
    dd CODE_45D_W2
    dd CODE_461_W2
    dd CODE_468_W2
    dd CODE_46F_W2
.branch_3cb:
    push ecx
    push edx
    mov edx, eax
    cmp eax, 5
    ja short .branch_42f
    jmp dword cs:[eax*4 + CODE_434_W2]
.branch_3dc:
    xor eax, eax
    jmp short .branch_3f3
.branch_3e0:
    mov eax, 1
    jmp short .branch_3f3
.branch_3e7:
    mov eax, 5
    jmp short .branch_3f3
.branch_3ee:
    mov eax, 6
.branch_3f3:
    mov word [STATE_14F8_W2], 1
    call .branch_540
    mov eax, STATE_9318_W2
    xor edx, edx
    mov ecx, 0x64
    call FUNCTION_1BD11
    mov eax, CODE_42C_W2
    call FUNCTION_1C1D0
    movsx eax, word [STATE_14FE_W2]
    mov eax, dword [eax*4 + STATE_14D0_W2]
    call FUNCTION_1C244
.branch_42f:
    pop edx
    pop ecx
    ret
    nop
; Symbolic code-pointer dispatch table
    dd CODE_4E1_W2
    dd CODE_4E1_W2
    dd CODE_4E1_W2
    dd CODE_4E5_W2
    dd CODE_4EC_W2
    dd CODE_4F3_W2
    dd CODE_4FA_W2
    dd CODE_501_W2
.branch_453:
    cmp eax, 7
    ja short .branch_487
    jmp dword cs:[eax*4 + CODE_4B4_W2]
.branch_460:
    xor eax, eax
    jmp short .branch_488
.branch_464:
    mov eax, 1
    jmp short .branch_488
.branch_46b:
    mov eax, 2
    jmp short .branch_488
.branch_472:
    mov eax, 3
    jmp short .branch_488
.branch_479:
    mov eax, 4
    jmp short .branch_488
.branch_480:
    mov eax, 5
    jmp short .branch_488
.branch_487:
    ret
.branch_488:
    mov word [STATE_14FA_W2], 1
    call .branch_5b5
    movsx eax, word [STATE_14FC_W2]
    mov eax, dword [eax*4 + STATE_14D0_W2]
    jmp near FUNCTION_1C99C
    push edx
    cmp word [STATE_14F8_W2], 0
    je short .branch_4d4
    call FUNCTION_1C7D8
    mov edx, 0x63
.branch_4be:
    mov eax, dword [edx*4 + STATE_94AC_W2]
    call FUNCTION_1BCB8
    dec edx
    test edx, edx
    jge short .branch_4be
    call FUNCTION_1C148
.branch_4d4:
    cmp word [STATE_14FA_W2], 0
    je short .branch_4ff
    call FUNCTION_1C9EC
    mov edx, 0x11
.branch_4e8:
    mov eax, dword [edx*4 + STATE_92D0_W2]
    call FUNCTION_1BCB8
    dec edx
    cmp edx, 1
    jge short .branch_4e8
    call FUNCTION_1C934
.branch_4ff:
    pop edx
    ret
    push ecx
    push esi
    push edi
    mov edi, edx
    mov ecx, ebx
    cmp word [STATE_14F8_W2], 0
    je short .branch_53c
    mov esi, eax
    shl esi, 2
    cmp dword [esi + STATE_94A8_W2], 0
    je short .branch_53c
    push eax
    push 1
    mov eax, dword [esi + STATE_94A8_W2]
    xor edx, edx
    mov ebx, edi
    call FUNCTION_1C500
    test eax, eax
    jle short .branch_53c
    inc dword [esi + STATE_9318_W2]
.branch_53c:
    pop edi
    pop esi
    pop ecx
    ret
.branch_540:
    push ebx
    push ecx
    sub esp, 0xc
    mov ebx, eax
    mov ecx, edx
    mov edx, esp
    call FUNCTION_1BE7C
    test eax, eax
    je short .branch_565
    call FUNCTION_1BDA8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1E80
.branch_565:
    cmp ecx, 1
    jg short .branch_57f
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, edx
    jmp short .branch_595
.branch_57f:
    push strict dword 0x2b66
    mov eax, ebx
    mov edx, 8
    mov ebx, 2
    mov ecx, 0x10
.branch_595:
    call FUNCTION_1C048
    test eax, eax
    je short .branch_5af
    call FUNCTION_1BDA8
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1E80
.branch_5af:
    add esp, 0xc
    pop ecx
    pop ebx
    ret
.branch_5b5:
    push edx
    cmp eax, 3
    je short .branch_5c0
    cmp eax, 4
    jne short .branch_5c5
.branch_5c0:
    mov edx, 0x330
.branch_5c5:
    call FUNCTION_1C8D0
    mov edx, eax
    test eax, eax
    je short .branch_5e8
    call FUNCTION_1C148
    mov eax, edx
    call FUNCTION_1C860
    mov edx, eax
    mov eax, 0xa
    call FUNCTION_1E80
.branch_5e8:
    pop edx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    xor esi, esi
    call FUNCTION_1B872
    call FUNCTION_DB4F
    mov word [STATE_15E3_W2], 1
    cmp byte [STATE_AFF9_W2], 6
    je short .branch_61e
    movzx eax, byte [STATE_AFF9_W2]
    call .branch_3cb
    mov esi, 0x118000
.branch_61e:
    cmp byte [STATE_AFFA_W2], 8
    je short .branch_639
    movzx eax, byte [STATE_AFFA_W2]
    call .branch_453
    add esi, strict dword 0x2a800
.branch_639:
    add esi, strict dword 0x10000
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
    call FUNCTION_1B872
    mov edx, eax
    call FUNCTION_1B88B
    mov ebx, esi
    test esi, esi
    je short .branch_697
    cmp esi, eax
    jle short .branch_697
    sub esi, eax
    jmp short .branch_699
.branch_697:
    xor esi, esi
.branch_699:
    lea eax, [esi + 0x80000]
    cmp edx, eax
    jl short .branch_6e5
    test esi, esi
    jle short .branch_6c7
    lea eax, [esi + 0x2000]
    call FUNCTION_1B8A0
    mov edi, eax
    test eax, eax
    jne short .branch_6c7
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1E80
.branch_6c7:
    mov eax, STATE_9248_W2
    call FUNCTION_E7EE
    test esi, esi
    jle near .branch_793
    mov eax, edi
    call FUNCTION_1B8BC
    jmp near .branch_793
.branch_6e5:
    cmp edx, strict dword 0x80000
    jl short .branch_748
    test esi, esi
    jle short .branch_711
    lea eax, [edx - 0x80000]
    call FUNCTION_1B8A0
    mov edi, eax
    test eax, eax
    jne short .branch_711
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1E80
.branch_711:
    mov eax, STATE_9248_W2
    call FUNCTION_E7EE
    test esi, esi
    jle near .branch_793
    mov eax, edi
    call FUNCTION_1B8BC
    call FUNCTION_1B872
    mov edx, eax
    call FUNCTION_1B88B
    add eax, edx
    cmp ebx, eax
    jle short .branch_793
    mov eax, 0x63
    mov edx, STATE_BD_W2
    jmp short .branch_78e
.branch_748:
    cmp edx, strict dword 0x40000
    jl short .branch_784
    mov eax, STATE_9248_W2
    call FUNCTION_E7EE
    call FUNCTION_1B872
    mov edx, eax
    call FUNCTION_1B88B
    add eax, edx
    cmp ebx, eax
    jle short .branch_778
    mov eax, 0x63
    mov edx, STATE_FF_W2
    jmp short .branch_78e
.branch_778:
    mov eax, 0x63
    mov edx, STATE_147_W2
    jmp short .branch_78e
.branch_784:
    mov eax, 6
    mov edx, STATE_BC_W2
.branch_78e:
    call FUNCTION_1E80
.branch_793:
    mov eax, 0x10000
    call FUNCTION_1B8CE
    mov esi, eax
    test eax, eax
    jne short .branch_7b2
    mov eax, 7
    mov edx, STATE_BC_W2
    call FUNCTION_1E80
.branch_7b2:
    cmp byte [STATE_AFFA_W2], 8
    je short .branch_7d7
    xor edx, edx
.branch_7bd:
    mov eax, 0x67
    add eax, edx
    cwde
    call .branch_334
    mov dword [edx*4 + STATE_92D4_W2], eax
    inc edx
    cmp edx, 0x11
    jl short .branch_7bd
.branch_7d7:
    cmp byte [STATE_AFF9_W2], 6
    je short .branch_7e5
    call .branch_2b2
.branch_7e5:
    mov eax, esi
    call FUNCTION_1B8E8
    jmp near FUNCTION_656C
    push ebx
    push ecx
    push edx
    cmp ax, word [STATE_33F6_W2]
    jne near .branch_8d2
    cwde
    cmp byte [eax + STATE_B332_W2], 3
    jne near .branch_8d2
    cmp word [nosplit eax*2 + STATE_AFA0_W2], strict word 0x140
    jg near .branch_8d2
    movsx eax, word [STATE_14FE_W2]
    push eax
    movsx eax, word [STATE_14FC_W2]
    push eax
    push dword [STATE_B0CC_W2]
    push dword [STATE_B0D8_W2]
    movsx eax, word [STATE_14FA_W2]
    push eax
    movsx eax, word [STATE_14F8_W2]
    push eax
    push strict dword STATE_179_W2
    push strict dword STATE_91E0_W2
    call FUNCTION_1D1CB
    add esp, 0x20
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xaa
    mov ebx, STATE_91E0_W2
    mov ecx, 0x274
    call FUNCTION_F6A5
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xb4
    mov ebx, STATE_91E0_W2
    mov ecx, 0x274
    call FUNCTION_F6A5
    push dword [STATE_14BC_W2]
    push dword [STATE_14C8_W2]
    push dword [STATE_14C4_W2]
    push strict dword STATE_19B_W2
    push strict dword STATE_91E0_W2
    call FUNCTION_1D1CB
    add esp, 0x14
    push strict dword 0xff
    xor eax, eax
    mov edx, 0xbe
    mov ebx, STATE_91E0_W2
    mov ecx, 0x274
    call FUNCTION_F6A5
.branch_8d2:
    pop edx
    pop ecx
    pop ebx
    ret
%endif
