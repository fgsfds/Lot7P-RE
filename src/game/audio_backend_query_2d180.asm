bits 32

; Audio/library operation at retail campaign 0x2d180; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_2d180:
; 10 symbolic dispatch code pointers
    dd CODE_BASE + .branch_36
    dd CODE_BASE + .branch_49
    dd CODE_BASE + .branch_4f
    dd CODE_BASE + .branch_55
    dd CODE_BASE + .branch_81
    dd CODE_BASE + .branch_5b
    dd CODE_BASE + .branch_65
    dd CODE_BASE + .branch_6b
    dd CODE_BASE + .branch_71
    dd CODE_BASE + .branch_77
.branch_28:
    inc eax
    cmp eax, 9
    ja short .branch_81
    jmp dword cs:[eax*4 + CODE_2D180]
.branch_36:
    mov eax, dword [STATE_2720]
    inc eax
    cmp eax, 9
    ja short .branch_81
    jmp dword cs:[eax*4 + CODE_2D180]
.branch_49:
    mov eax, STATE_E48
    ret
.branch_4f:
    mov eax, STATE_E60
    ret
.branch_55:
    mov eax, STATE_E7C
    ret
.branch_5b:
    mov eax, dword [STATE_2724]
    jmp near FUNCTION_30FBC
.branch_65:
    mov eax, STATE_EAC
    ret
.branch_6b:
    mov eax, STATE_ED0
    ret
.branch_71:
    mov eax, STATE_EF8
    ret
.branch_77:
    mov eax, dword [STATE_2724]
    jmp near FUNCTION_31085
.branch_81:
    mov eax, STATE_F18
    ret
    nop
.branch_88:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x58
    mov ebx, eax
    xor edx, edx
    xor eax, eax
    mov dword [esp + 0x54], edx
    mov edi, 0xffffffff
    xor cl, cl
.branch_a1:
    add eax, 0x20
    mov dword [eax + STATE_EFA1C], edi
    mov dword [eax + STATE_EFA20], edi
    mov dword [eax + STATE_EFA24], edi
    mov dword [eax + STATE_EFA28], edi
    mov dword [eax + STATE_EFA2C], edi
    add edx, 9
    mov dword [eax + STATE_EFA30], edi
    add edx, 9
    mov dword [eax + STATE_EFA34], edi
    mov byte [edx + STATE_F2B7A], cl
    mov dword [eax + STATE_EFA38], edi
    mov byte [edx + STATE_F2B83], cl
    cmp eax, strict dword 0x1000
    jne short .branch_a1
    mov ecx, 0x100
    mov eax, STATE_F38
    mov dword [esp + 0x54], ecx
    call FUNCTION_2F3C3
    mov edx, eax
    test eax, eax
    jne short .branch_11b
    mov edi, 6
    mov eax, 0xffffffff
    mov dword [STATE_2720], edi
    jmp near .branch_2b3
.branch_11b:
    mov edi, STATE_F0A3C
    mov esi, eax
    push edi
.branch_123:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_13f
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_123
.branch_13f:
    pop edi
    mov esi, STATE_F44
    push edi
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    dec ecx
    mov al, 0
    repne scasb
    dec edi
.branch_14e:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_16a
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_14e
.branch_16a:
    pop edi
    mov edi, STATE_26C1
    mov esi, edx
    push edi
.branch_173:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_18f
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_173
.branch_18f:
    pop edi
    mov esi, STATE_F44
    push edi
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    dec ecx
    mov al, 0
    repne scasb
    dec edi
.branch_19e:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_1ba
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_19e
.branch_1ba:
    pop edi
    mov edi, esp
    mov esi, STATE_F0A3C
    push edi
.branch_1c3:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_1df
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_1c3
.branch_1df:
    pop edi
    mov edi, esp
    mov esi, ebx
    mov edx, STATE_F4C
    push edi
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    dec ecx
    mov al, 0
    repne scasb
    dec edi
.branch_1f2:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_20e
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_1f2
.branch_20e:
    pop edi
    mov eax, esp
    call FUNCTION_250A2
    mov ecx, eax
    test eax, eax
    jne short .branch_235
    mov esi, 7
    mov eax, 0xffffffff
    mov dword [STATE_2720], esi
    add esp, 0x58
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_235:
    mov edi, 0x50
.branch_23a:
    mov eax, esp
    mov edx, edi
    mov ebx, ecx
    call FUNCTION_3109C
    test eax, eax
    je short .branch_2aa
    cmp byte [esp], 0x23
    je short .branch_23a
    lea eax, [esp + 0x54]
    push eax
    push strict dword STATE_F50
    lea eax, [esp + 8]
    push eax
    call FUNCTION_2F466
    add esp, 0xc
    cmp eax, 1
    jne short .branch_23a
    mov eax, dword [esp + 0x54]
    lea eax, [eax + eax*8]
    add eax, strict dword STATE_F2B8C
    push eax
    mov eax, dword [esp + 0x58]
    shl eax, 4
    add eax, strict dword STATE_EFA3C
    lea edx, [eax + 0xc]
    push edx
    lea edx, [eax + 8]
    push edx
    lea edx, [eax + 4]
    push edx
    push eax
    lea eax, [esp + 0x64]
    push eax
    push strict dword STATE_F54
    lea eax, [esp + 0x1c]
    push eax
    call FUNCTION_2F466
    add esp, 0x20
    jmp short .branch_23a
.branch_2aa:
    mov eax, ecx
    call FUNCTION_25284
    xor eax, eax
.branch_2b3:
    add esp, 0x58
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_2bc:
    push ebx
    push ecx
    push edx
    push esi
    mov edx, dword [STATE_F3498]
    shl eax, 4
    mov edx, dword [eax + edx*4 + STATE_EFA3C]
    test byte [edx + STATE_F0E8C], 1
    je short .branch_32e
    lea eax, [edx*8]
    sub eax, edx
    shl eax, 2
    lea ebx, [edx*4]
    add eax, strict dword STATE_F0F8C
    cli
    call FUNCTION_31654
    mov ecx, dword [ebx + STATE_F0A8C]
    test ecx, ecx
    je short .branch_310
    mov eax, ecx
    xor esi, esi
    call FUNCTION_23A08
    mov dword [ebx + STATE_F0A8C], esi
.branch_310:
    lea eax, [edx*8]
    mov ebx, edx
    sub eax, edx
    xor ebx, edx
    mov word [eax*4 + STATE_F0F8C], bx
    and byte [edx + STATE_F0E8C], 0xfe
    sti
    cld
.branch_32e:
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_338:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, strict dword 0x110
    mov edx, eax
    mov eax, dword [STATE_F3498]
    shl edx, 4
    mov ebp, dword [edx + eax*4 + STATE_EFA3C]
    test byte [ebp + STATE_F0E8C], 1
    jne short .branch_363
    cmp ebp, -1
    jne short .branch_36a
.branch_363:
    xor eax, eax
    jmp near .branch_503
.branch_36a:
    lea eax, [ebp*8]
    lea edx, [eax + ebp]
    cmp byte [edx + STATE_F2B8C], 0
    jne short .branch_38c
    xor eax, eax
    add esp, strict dword 0x110
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_38c:
    lea edi, [esp + 0xc0]
    mov esi, STATE_F0A3C
    push edi
.branch_399:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_3b5
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_399
.branch_3b5:
    pop edi
    mov esi, STATE_F2B8C
    lea edi, [esp + 0xc0]
    add esi, edx
    push edi
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    dec ecx
    mov al, 0
    repne scasb
    dec edi
.branch_3cd:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_3e9
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_3cd
.branch_3e9:
    pop edi
    lea edi, [esp + 0xc0]
    mov esi, STATE_F6C
    mov edx, esp
    push edi
    db 0x2b, 0xc9 ; sub ecx, ecx (load-form encoding)
    dec ecx
    mov al, 0
    repne scasb
    dec edi
.branch_401:
    mov al, byte [esi]
    mov byte [edi], al
    cmp al, 0
    je near .branch_41d
    mov al, byte [esi + 1]
    add esi, 2
    mov byte [edi + 1], al
    add edi, 2
    cmp al, 0
    jne short .branch_401
.branch_41d:
    pop edi
    lea eax, [esp + 0xc0]
    call FUNCTION_31100
    test eax, eax
    je short .branch_450
    mov ecx, 4
    mov dword [STATE_2724], eax
    mov eax, 0xffffffff
    mov dword [STATE_2720], ecx
    add esp, strict dword 0x110
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_450:
    xor edx, edx
    mov dx, word [esp + 0x55]
    lea eax, [edx*8]
    add eax, edx
    shl eax, 3
    add eax, edx
    call FUNCTION_23658
    mov esi, eax
    test eax, eax
    jne short .branch_48d
    mov ebx, 1
    mov eax, 0xffffffff
    mov dword [STATE_2720], ebx
    add esp, strict dword 0x110
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_48d:
    push 1
    mov ebx, STATE_F0F8C
    push eax
    lea eax, [ebp*8]
    lea edx, [esp + 8]
    sub eax, ebp
    mov ecx, STATE_F348C
    shl eax, 2
    push strict dword 0x800
    add ebx, eax
    lea eax, [esp + 0xcc]
    call FUNCTION_311E8
    mov edx, eax
    test eax, eax
    je short .branch_4ed
    mov eax, esi
    call FUNCTION_23A08
    mov dword [STATE_2724], edx
    mov edx, 4
    mov eax, 0xffffffff
    mov dword [STATE_2720], edx
    add esp, strict dword 0x110
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_4ed:
    mov bh, byte [ebp + STATE_F0E8C]
    or bh, 1
    mov dword [ebp*4 + STATE_F0A8C], esi
    mov byte [ebp + STATE_F0E8C], bh
.branch_503:
    add esp, strict dword 0x110
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_510:
    push ebx
    push edx
    sub esp, 0x1c
    mov edx, 0x100
    mov ebx, esp
    add eax, 0xf
    mov dword [esp], edx
    shr eax, 4
    mov edx, esp
    mov dword [esp + 4], eax
    mov eax, 0x31
    call FUNCTION_25F43
    cmp dword [esp + 0x18], 0
    je short .branch_540
    xor eax, eax
    jmp short .branch_54b
.branch_540:
    mov eax, dword [esp]
    and eax, strict dword 0xffff
    shl eax, 4
.branch_54b:
    add esp, 0x1c
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    mov ebx, eax
    mov eax, dword [STATE_F3498]
    shl edx, 4
    mov edx, dword [edx + eax*4 + STATE_EFA3C]
    test byte [edx + STATE_F0E8C], 1
    je short .branch_584
    lea eax, [edx*8]
    sub eax, edx
    shl eax, 2
    mov edx, ebx
    add eax, strict dword STATE_F0F8C
    jmp short .branch_588
.branch_584:
    mov edx, ebx
    xor eax, eax
.branch_588:
    call FUNCTION_33940
    pop ebx
    ret
    nop
    push ecx
    push esi
    mov ecx, edx
    mov esi, ebx
    cmp eax, 9
    jne short .branch_5d7
    mov eax, dword [STATE_F3498]
    shl edx, 4
    mov eax, dword [edx + eax*4 + STATE_F023C]
    test byte [eax + STATE_F0E8C], 1
    je short .branch_5e8
    lea edx, [ecx + 0x80]
    push 9
    lea eax, [edx*8]
    mov ebx, ecx
    sub eax, edx
    mov ecx, esi
    shl eax, 2
    mov edx, 1
    add eax, strict dword STATE_F0F8C
    jmp short .branch_5e3
.branch_5d7:
    mov edx, 1
    push eax
    mov ebx, ecx
    mov ecx, esi
    xor eax, eax
.branch_5e3:
    call FUNCTION_327A8
.branch_5e8:
    pop esi
    pop ecx
    ret
    nop
    push ecx
    mov ecx, eax
    mov eax, edx
    mov edx, ecx
    call FUNCTION_32DD0
    pop ecx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    jmp near FUNCTION_33B68
    lea eax, [byte eax + 0]
    jmp near FUNCTION_33A80
    lea eax, [byte eax + 0]
    push edx
    xor edx, edx
.branch_60f:
    mov eax, edx
    inc edx
    call .branch_2bc
    cmp edx, strict dword 0x100
    jl short .branch_60f
    pop edx
    ret
    lea eax, [byte eax + 0]
    push edx
    test eax, eax
    jge short .branch_62b
    xor eax, eax
.branch_62b:
    cmp eax, strict dword 0xff
    jl short .branch_637
    mov eax, 0xff
.branch_637:
    mov edx, eax
    mov dword [STATE_2718], eax
    sar edx, 1
    xor eax, eax
    call FUNCTION_31D34
    pop edx
    ret
    lea eax, [byte eax + 0]
    mov eax, dword [STATE_2718]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_654:
    push ebx
    push ecx
    push edx
    push edi
    sub esp, 8
    mov edx, dword [STATE_271C]
    test edx, edx
    jle short .branch_675
    lea ecx, [edx + 1]
    xor eax, eax
    mov dword [STATE_271C], ecx
    jmp near .branch_72e
.branch_675:
    xor ebx, ebx
    mov eax, esp
    mov dword [STATE_2720], ebx
    mov dword [STATE_271C], ebx
    call FUNCTION_33E20
    cmp byte [esp + 4], 7
    jbe short .branch_6a9
    mov ebx, 5
    mov eax, 0xffffffff
    mov dword [STATE_2720], ebx
    add esp, 8
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_6a9:
    cmp dword [STATE_2714], 0
    jne short .branch_6f4
    mov eax, 0x800
    call .branch_510
    mov edx, eax
    mov dword [STATE_F348C], eax
    test eax, eax
    jne short .branch_6e4
    call FUNCTION_34388
    mov edx, 2
    mov eax, 0xffffffff
    mov dword [STATE_2720], edx
    add esp, 8
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_6e4:
    mov edi, 1
    mov dword [STATE_F3490], eax
    mov dword [STATE_2714], edi
.branch_6f4:
    mov edx, 0x18
    mov eax, esp
    mov word [esp], dx
    call FUNCTION_3429C
    test eax, eax
    je short .branch_724
    mov dword [STATE_2724], eax
    mov dword [STATE_2720], 4
    mov eax, 0xffffffff
    add esp, 8
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_724:
    mov dword [STATE_271C], 1
.branch_72e:
    add esp, 8
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    xor edx, edx
    mov ebx, dword [STATE_271C]
    mov dword [STATE_2720], edx
    test ebx, ebx
    jle short .branch_75f
    lea ecx, [ebx - 1]
    mov dword [STATE_271C], ecx
    test ecx, ecx
    jne short .branch_75f
    call FUNCTION_34388
.branch_75f:
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    call .branch_654
    test eax, eax
    jne near .branch_862
    call FUNCTION_30D28
    lea edx, [eax - 1]
    shr edx, 0x12
    mov dword [STATE_F3494], eax
    mov dword [STATE_F3498], edx
    test edx, edx
    jge short .branch_798
    xor ebx, ebx
    mov dword [STATE_F3498], ebx
.branch_798:
    cmp dword [STATE_F3498], 3
    jle short .branch_7ab
    mov dword [STATE_F3498], 3
.branch_7ab:
    xor edx, edx
    xor eax, eax
    xor ebx, ebx
.branch_7b1:
    add edx, 4
    add eax, 9
    add ebx, 4
    xor cl, cl
    xor ebp, ebp
    xor ch, ch
    add eax, 9
    add edx, 4
    mov byte [ebx + STATE_F0E88], ch
    mov byte [eax + STATE_F2B7A], cl
    mov byte [ebx + STATE_F0E89], ch
    mov dword [edx + STATE_F0A84], ebp
    mov byte [ebx + STATE_F0E8A], ch
    add eax, 9
    add edx, 4
    add eax, 9
    add edx, 4
    mov byte [ebx + STATE_F0E8B], ch
    mov byte [eax + STATE_F2B71], cl
    mov dword [edx + STATE_F0A80], ebp
    mov byte [eax + STATE_F2B7A], cl
    mov dword [edx + STATE_F0A84], ebp
    mov byte [eax + STATE_F2B83], cl
    mov dword [edx + STATE_F0A88], ebp
    cmp ebx, strict dword 0x100
    jl short .branch_7b1
    mov esi, 0xff
    mov edx, 0x7f
    xor eax, eax
    mov dword [STATE_2718], esi
    call FUNCTION_31D34
    mov eax, STATE_26B4
    call .branch_88
    test eax, eax
    jne short .branch_862
    call FUNCTION_30D28
    xor edx, edx
.branch_84e:
    mov eax, edx
    call .branch_338
    test eax, eax
    jne short .branch_862
    inc edx
    cmp edx, strict dword 0x100
    jl short .branch_84e
.branch_862:
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    xor edx, edx
.branch_86d:
    mov eax, edx
    inc edx
    call .branch_2bc
    cmp edx, strict dword 0x100
    jl short .branch_86d
    xor edx, edx
    mov ebx, dword [STATE_271C]
    mov dword [STATE_2720], edx
    test ebx, ebx
    jle short .branch_8a1
    lea ecx, [ebx - 1]
    mov dword [STATE_271C], ecx
    test ecx, ecx
    jne short .branch_8a1
    call FUNCTION_34388
.branch_8a1:
    pop edx
    pop ecx
    pop ebx
    ret
