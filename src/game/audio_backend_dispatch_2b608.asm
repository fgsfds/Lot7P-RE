bits 32

; Audio/library operation at retail campaign 0x2b608; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_dispatch_2b608:
; 7 symbolic dispatch code pointers
    dd CODE_BASE + .branch_129
    dd CODE_BASE + .branch_161
    dd CODE_BASE + .branch_19a
    dd CODE_BASE + .branch_1d3
    dd CODE_BASE + .branch_22f
    dd CODE_BASE + .branch_259
    dd CODE_BASE + .branch_283
.branch_1c:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    mov dword [esp], eax
    cmp dword [STATE_1FEC], 0
    je near .branch_31b
    mov ecx, dword [STATE_EF1D0]
    test ecx, ecx
    je near .branch_31b
    xor ebp, ebp
.branch_45:
    cmp ebp, dword [ecx + 0xc]
    je near .branch_2b6
    mov esi, dword [ecx + 8]
    cmp ebp, esi
    jne near .branch_2b6
    mov eax, dword [ecx + 0x18]
    inc eax
    xor edx, edx
    mov dl, byte [eax - 1]
    mov dword [ecx + 0x18], eax
    cmp edx, strict dword 0xff
    jne near .branch_fa
    mov edx, eax
    inc edx
    xor eax, eax
    mov al, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    inc edx
    movzx edi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp eax, 0x2f
    jb short .branch_e8
    jbe short .branch_92
    cmp eax, 0x51
    je short .branch_a2
    jmp short .branch_e8
.branch_92:
    mov eax, dword [STATE_EF218]
    dec eax
    mov dword [ecx + 0xc], esi
    mov dword [STATE_EF218], eax
    jmp short .branch_e8
.branch_a2:
    mov eax, edx
    mov ebx, esi
    mov edx, 3
.branch_ab:
    mov esi, edx
    dec edx
    test esi, esi
    je short .branch_bd
    shl ebx, 8
    movzx esi, byte [eax]
    inc eax
    add ebx, esi
    jmp short .branch_ab
.branch_bd:
    mov eax, 0x3938700
    mov edx, eax
    sar edx, 0x1f
    idiv ebx
    mov edx, dword [STATE_EF21C]
    imul edx, eax
    mov ebx, 0x3c
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov edx, eax
    mov eax, dword [esp]
    call FUNCTION_24ED6
.branch_e8:
    add dword [ecx + 0x18], edi
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_fa:
    test dl, 0x80
    je short .branch_104
    mov dword [ecx + 0x10], edx
    jmp short .branch_10d
.branch_104:
    lea ebx, [eax - 1]
    mov edx, dword [ecx + 0x10]
    mov dword [ecx + 0x18], ebx
.branch_10d:
    mov eax, edx
    sar edx, 4
    sub edx, 8
    and eax, 0xf
    cmp edx, 6
    ja near .branch_2a7
    jmp dword cs:[edx*4 + CODE_2B608]
.branch_129:
    mov edx, dword [ecx + 0x18]
    inc edx
    xor ebx, ebx
    movzx esi, byte [edx - 1]
    mov edi, edx
    mov dword [ecx + 0x18], edx
    inc edi
    mov bl, byte [edx]
    mov edx, dword [STATE_2000]
    mov dword [ecx + 0x18], edi
    cmp ebp, dword [edx]
    je near .branch_2a7
    mov edi, edx
    mov edx, esi
    call dword [edi]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_161:
    mov edx, dword [ecx + 0x18]
    inc edx
    xor ebx, ebx
    mov bl, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    inc edx
    mov edi, dword [STATE_2000]
    movzx esi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp ebp, dword [edi + 4]
    je near .branch_2a7
    mov edx, ebx
    mov ebx, esi
    call dword [edi + 4]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_19a:
    mov edx, dword [ecx + 0x18]
    inc edx
    xor ebx, ebx
    mov bl, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    inc edx
    mov edi, dword [STATE_2000]
    movzx esi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp ebp, dword [edi + 8]
    je near .branch_2a7
    mov edx, ebx
    mov ebx, esi
    call dword [edi + 8]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_1d3:
    mov ebx, dword [ecx + 0x18]
    inc ebx
    xor edx, edx
    mov esi, ebx
    mov dl, byte [ebx - 1]
    inc esi
    mov dword [ecx + 0x18], ebx
    xor ebx, ebx
    mov bl, byte [esi - 1]
    mov dword [ecx + 0x18], esi
    cmp edx, 0x7e
    jne short .branch_1f3
    inc esi
    mov dword [ecx + 0x18], esi
.branch_1f3:
    cmp edx, 7
    jne short .branch_20e
    mov edx, ebx
    call .branch_360
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_20e:
    mov esi, dword [STATE_2000]
    cmp ebp, dword [esi + 0xc]
    je near .branch_2a7
    call dword [esi + 0xc]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_22f:
    mov edx, dword [ecx + 0x18]
    inc edx
    mov ebx, dword [STATE_2000]
    movzx esi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp ebp, dword [ebx + 0x10]
    je short .branch_2a7
    mov edx, esi
    call dword [ebx + 0x10]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_259:
    mov edx, dword [ecx + 0x18]
    inc edx
    mov ebx, dword [STATE_2000]
    movzx esi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp ebp, dword [ebx + 0x14]
    je short .branch_2a7
    mov edx, esi
    call dword [ebx + 0x14]
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_283:
    mov edx, dword [ecx + 0x18]
    inc edx
    movzx edi, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    inc edx
    xor ebx, ebx
    mov esi, dword [STATE_2000]
    mov bl, byte [edx - 1]
    mov dword [ecx + 0x18], edx
    cmp ebp, dword [esi + 0x18]
    je short .branch_2a7
    mov edx, edi
    call dword [esi + 0x18]
.branch_2a7:
    mov eax, ecx
    call FUNCTION_2B578
    mov dword [ecx + 8], eax
    jmp near .branch_45
.branch_2b6:
    dec dword [ecx + 8]
    mov eax, dword [STATE_EF218]
    mov ecx, dword [ecx]
    cmp ebp, eax
    jne short .branch_313
    mov edx, dword [STATE_EF1D0]
    test edx, edx
    je short .branch_2fb
.branch_2ce:
    mov ebx, dword [STATE_EF218]
    mov eax, dword [edx + 0x14]
    inc ebx
    mov dword [edx + 0x18], eax
    mov eax, edx
    mov dword [STATE_EF218], ebx
    call FUNCTION_2B578
    mov dword [edx + 0xc], 1
    mov dword [edx + 8], eax
    mov dword [edx + 0x10], ebp
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_2ce
.branch_2fb:
    cmp ebp, dword [STATE_1FF4]
    jne short .branch_30d
    xor esi, esi
    mov dword [STATE_1FEC], esi
    jmp short .branch_31b
.branch_30d:
    mov ecx, dword [STATE_EF1D0]
.branch_313:
    test ecx, ecx
    jne near .branch_45
.branch_31b:
    add esp, 4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_328:
    push ebx
    push ecx
    push edx
    push esi
    cmp dword [STATE_2000], 0
    jne short .branch_33f
    mov eax, 0xffffffff
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_33f:
    xor ecx, ecx
.branch_341:
    mov edx, 0x7b
    mov esi, dword [STATE_2000]
    mov eax, ecx
    xor ebx, ebx
    inc ecx
    call dword [esi + 0xc]
    cmp ecx, 0x10
    jl short .branch_341
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_360:
    push ebx
    push ecx
    push esi
    mov ecx, eax
    mov ebx, edx
    mov dword [eax*4 + STATE_EF1D8], edx
    mov eax, dword [STATE_2000]
    cmp dword [eax + 0x24], 0
    jne short .branch_390
    imul ebx, dword [STATE_1FFC]
    mov esi, 0xff
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv esi
    mov ebx, eax
.branch_390:
    mov eax, dword [STATE_2000]
    cmp dword [eax + 0xc], 0
    je short .branch_3a7
    mov esi, eax
    mov edx, 7
    mov eax, ecx
    call dword [esi + 0xc]
.branch_3a7:
    pop esi
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push ecx
    push edx
    xor ebx, ebx
    xor ecx, ecx
.branch_3b3:
    mov eax, ebx
    mov edx, dword [ecx + STATE_EF1D8]
    call .branch_360
    inc ebx
    add ecx, 4
    cmp ebx, 0x10
    jl short .branch_3b3
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_3d0:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    cmp dword [STATE_2000], 0
    jne short .branch_3e9
    mov eax, 0xffffffff
    jmp near .branch_481
.branch_3e9:
    call .branch_328
    xor ecx, ecx
    xor esi, esi
    xor ebp, ebp
.branch_3f4:
    mov edx, 0x79
    mov edi, dword [STATE_2000]
    mov eax, ecx
    mov ebx, ebp
    call dword [edi + 0xc]
    mov edx, 0x64
    mov edi, dword [STATE_2000]
    mov eax, ecx
    mov ebx, ebp
    call dword [edi + 0xc]
    mov edx, 0x65
    mov edi, dword [STATE_2000]
    mov eax, ecx
    mov ebx, ebp
    call dword [edi + 0xc]
    mov edx, 6
    mov edi, dword [STATE_2000]
    mov ebx, 2
    mov eax, ecx
    call dword [edi + 0xc]
    mov edx, 0x26
    mov edi, dword [STATE_2000]
    mov eax, ecx
    mov ebx, ebp
    add esi, 4
    call dword [edi + 0xc]
    mov ebx, 0x5a
    inc ecx
    mov dword [esi + STATE_EF1D4], ebx
    cmp ecx, 0x10
    jl short .branch_3f4
    xor ecx, ecx
    xor esi, esi
.branch_469:
    mov eax, ecx
    mov edx, dword [esi + STATE_EF1D8]
    call .branch_360
    inc ecx
    add esi, 4
    cmp ecx, 0x10
    jl short .branch_469
    xor eax, eax
.branch_481:
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    cmp dword [STATE_2000], 0
    jne short .branch_49d
    mov eax, 0xffffff02
    pop edx
    pop ecx
    pop ebx
    ret
.branch_49d:
    cmp eax, strict dword 0xff
    jle short .branch_4a9
    mov eax, 0xff
.branch_4a9:
    test eax, eax
    jge short .branch_4af
    xor eax, eax
.branch_4af:
    mov ebx, dword [STATE_2000]
    mov ecx, dword [ebx + 0x24]
    mov dword [STATE_1FFC], eax
    test ecx, ecx
    je short .branch_4c6
    call dword [ebx + 0x24]
    jmp short .branch_4de
.branch_4c6:
    xor ebx, ebx
.branch_4c8:
    mov eax, ebx
    mov edx, dword [ecx + STATE_EF1D8]
    call .branch_360
    inc ebx
    add ecx, 4
    cmp ebx, 0x10
    jl short .branch_4c8
.branch_4de:
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push edx
    mov edx, dword [STATE_2000]
    test edx, edx
    jne short .branch_4f8
    mov eax, 0xffffff02
    pop edx
    pop ebx
    ret
.branch_4f8:
    mov ebx, dword [edx + 0x28]
    mov eax, edx
    test ebx, ebx
    je short .branch_507
    call dword [eax + 0x28]
    pop edx
    pop ebx
    ret
.branch_507:
    mov eax, dword [STATE_1FFC]
    pop edx
    pop ebx
    ret
    nop
    mov dword [STATE_1FF4], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    cmp dword [STATE_1FF0], 0
    je short .branch_52b
    mov dword [STATE_1FEC], 1
.branch_52b:
    ret
    push ebx
    cmp dword [STATE_1FF0], 0
    je short .branch_543
    xor ebx, ebx
    mov dword [STATE_1FEC], ebx
    call .branch_328
.branch_543:
    pop ebx
    ret
    lea eax, [byte eax + 0]
    mov eax, dword [STATE_1FEC]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    mov dword [STATE_2000], eax
    xor eax, eax
    ret
.branch_558:
    push ebx
    push edi
    cmp dword [STATE_1FF0], 0
    je short .branch_5ac
    mov eax, dword [STATE_1FF8]
    xor ebx, ebx
    call FUNCTION_24E4E
    mov dword [STATE_1FEC], ebx
    mov dword [STATE_1FF0], ebx
    call .branch_3d0
    mov eax, dword [STATE_2000]
    cmp dword [eax + 0x1c], 0
    je short .branch_58e
    call dword [eax + 0x1c]
.branch_58e:
    xor edi, edi
    mov eax, dword [STATE_1FE8]
    mov dword [STATE_EF1D0], edi
    mov dword [STATE_EF1D4], edi
    call FUNCTION_23A08
    mov dword [STATE_1FE8], edi
.branch_5ac:
    pop edi
    pop ebx
    ret
    nop
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 8
    mov esi, eax
    cmp dword [STATE_1FF0], 0
    je short .branch_5c8
    call .branch_558
.branch_5c8:
    mov ecx, dword [STATE_2000]
    mov dword [STATE_1FF4], edx
    test ecx, ecx
    jne short .branch_5e2
    mov eax, 0xffffff02
    jmp near .branch_817
.branch_5e2:
    cmp dword [esi], strict dword 0x6468544d
    je short .branch_5f8
    mov eax, 0xffffff03
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_5f8:
    mov ebx, 4
    add esi, 4
    xor eax, eax
    mov edx, esi
.branch_604:
    mov ecx, ebx
    dec ebx
    test ecx, ecx
    je short .branch_617
    xor ecx, ecx
    shl eax, 8
    mov cl, byte [edx]
    inc edx
    add eax, ecx
    jmp short .branch_604
.branch_617:
    mov edx, 2
    add esi, 4
    mov dword [esp], eax
    mov edi, esi
    xor eax, eax
.branch_626:
    mov ebx, edx
    dec edx
    test ebx, ebx
    je short .branch_639
    xor ebx, ebx
    shl eax, 8
    mov bl, byte [edi]
    inc edi
    add eax, ebx
    jmp short .branch_626
.branch_639:
    mov edi, 2
    mov ecx, eax
    lea edx, [esi + 2]
    xor eax, eax
.branch_645:
    mov ebx, edi
    dec edi
    test ebx, ebx
    je short .branch_658
    xor ebx, ebx
    shl eax, 8
    mov bl, byte [edx]
    inc edx
    add eax, ebx
    jmp short .branch_645
.branch_658:
    mov edx, 2
    mov dword [esp + 4], eax
    lea edi, [esi + 4]
    xor eax, eax
.branch_666:
    mov ebx, edx
    dec edx
    test ebx, ebx
    je short .branch_679
    xor ebx, ebx
    shl eax, 8
    mov bl, byte [edi]
    inc edi
    add eax, ebx
    jmp short .branch_666
.branch_679:
    mov dword [STATE_EF21C], eax
    cmp ecx, 1
    jle short .branch_691
    mov eax, 0xffffff04
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_691:
    mov ebp, dword [esp]
    xor eax, eax
    mov ebx, dword [esp + 4]
    mov dword [STATE_EF1D0], eax
    mov dword [STATE_EF1D4], eax
    add esi, ebp
    test ebx, ebx
    jne short .branch_6b8
    mov eax, 0xffffff05
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_6b8:
    lea eax, [ebx*8]
    sub eax, ebx
    shl eax, 2
    call FUNCTION_23658
    mov edi, eax
    mov dword [STATE_1FE8], eax
    test eax, eax
    jne short .branch_6e2
    mov eax, 0xffffff07
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_6e2:
    xor ebp, ebp
.branch_6e4:
    mov eax, dword [esp + 4]
    lea ecx, [eax - 1]
    mov dword [esp + 4], ecx
    test eax, eax
    je short .branch_75c
    cmp dword [esi], strict dword 0x6b72544d
    je short .branch_71b
    mov eax, dword [STATE_1FE8]
    call FUNCTION_23A08
    xor edx, edx
    mov eax, 0xffffff06
    mov dword [STATE_1FE8], edx
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_71b:
    mov ebx, 4
    lea edx, [esi + 4]
    mov eax, ebp
.branch_725:
    mov ecx, ebx
    dec ebx
    test ecx, ecx
    je short .branch_738
    xor ecx, ecx
    shl eax, 8
    mov cl, byte [edx]
    inc edx
    add eax, ecx
    jmp short .branch_725
.branch_738:
    mov edx, STATE_EF1D4
    mov ebx, STATE_EF1D0
    mov ecx, 4
    add esi, 8
    push ebp
    mov dword [edi + 0x14], esi
    add esi, eax
    mov eax, edi
    call FUNCTION_2DBE0
    add edi, 0x1c
    jmp short .branch_6e4
.branch_75c:
    mov eax, dword [STATE_2000]
    cmp dword [eax + 0x28], 0
    je short .branch_76f
    call dword [eax + 0x28]
    mov dword [STATE_1FFC], eax
.branch_76f:
    xor edi, edi
    mov edx, dword [STATE_EF1D0]
    mov dword [STATE_EF218], edi
    test edx, edx
    je short .branch_7b2
.branch_781:
    mov ebx, dword [STATE_EF218]
    mov eax, dword [edx + 0x14]
    inc ebx
    mov dword [edx + 0x18], eax
    mov eax, edx
    mov dword [STATE_EF218], ebx
    call FUNCTION_2B578
    mov dword [edx + 0xc], 1
    mov dword [edx + 0x10], 0
    mov dword [edx + 8], eax
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_781
.branch_7b2:
    mov eax, dword [STATE_2000]
    cmp dword [eax + 0x20], 0
    je short .branch_7c2
    call .branch_820
.branch_7c2:
    call .branch_3d0
    mov edx, dword [STATE_EF21C]
    mov eax, edx
    shl eax, 4
    sub eax, edx
    lea edx, [eax*8]
    mov ebx, 0x3c
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    xor ecx, ecx
    mov ebx, 1
    mov edx, eax
    mov eax, CODE_2B624
    mov esi, 1
    call FUNCTION_24D4B
    mov dword [STATE_1FF8], eax
    call FUNCTION_24EB2
    mov dword [STATE_1FF0], esi
    mov dword [STATE_1FEC], esi
    xor eax, eax
.branch_817:
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
.branch_820:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov edx, dword [STATE_EF1D0]
    test edx, edx
    je near .branch_8fc
.branch_834:
    xor esi, esi
.branch_836:
    mov ebx, dword [edx + 0x18]
    inc ebx
    xor eax, eax
    mov al, byte [ebx - 1]
    mov dword [edx + 0x18], ebx
    cmp eax, strict dword 0xff
    jne short .branch_876
    mov eax, ebx
    inc eax
    xor ebx, ebx
    mov bl, byte [eax - 1]
    mov dword [edx + 0x18], eax
    inc eax
    xor ecx, ecx
    mov cl, byte [eax - 1]
    mov dword [edx + 0x18], eax
    cmp ebx, 0x2f
    jne short .branch_867
    mov esi, 1
.branch_867:
    mov edi, dword [edx + 0x18]
    add edi, ecx
    mov eax, edx
    mov dword [edx + 0x18], edi
    jmp near .branch_8e5
.branch_876:
    test al, 0x80
    je short .branch_87f
    mov dword [edx + 0x10], eax
    jmp short .branch_886
.branch_87f:
    dec ebx
    mov eax, dword [edx + 0x10]
    mov dword [edx + 0x18], ebx
.branch_886:
    mov ebp, eax
    sar eax, 4
    and ebp, 0xf
    mov ebx, dword [eax*4 + MIDI_PAYLOAD_LENGTHS]
    cmp eax, 0xb
    jne short .branch_8a3
    mov edi, dword [edx + 0x18]
    cmp byte [edi], 0x7e
    jne short .branch_8a3
    inc ebx
.branch_8a3:
    cmp ebp, 9
    jne short .branch_8c3
    cmp eax, ebp
    jne short .branch_8db
    mov eax, dword [edx + 0x18]
    mov ecx, dword [STATE_2000]
    mov al, byte [eax]
    and eax, strict dword 0xff
    add eax, strict dword 0x80
    jmp short .branch_8d8
.branch_8c3:
    cmp eax, 0xc
    jne short .branch_8db
    mov eax, dword [edx + 0x18]
    mov ecx, dword [STATE_2000]
    mov al, byte [eax]
    and eax, strict dword 0xff
.branch_8d8:
    call dword [ecx + 0x20]
.branch_8db:
    mov ecx, dword [edx + 0x18]
    add ecx, ebx
    mov eax, edx
    mov dword [edx + 0x18], ecx
.branch_8e5:
    call FUNCTION_2B578
    test esi, esi
    je near .branch_836
    mov edx, dword [edx]
    test edx, edx
    jne near .branch_834
.branch_8fc:
    xor ebp, ebp
    mov edx, dword [STATE_EF1D0]
    mov dword [STATE_EF218], ebp
    test edx, edx
    je short .branch_936
    xor ebx, ebx
.branch_910:
    mov eax, dword [edx + 0x14]
    mov dword [edx + 0x18], eax
    inc dword [STATE_EF218]
    mov eax, edx
    call FUNCTION_2B578
    mov dword [edx + 0xc], 1
    mov dword [edx + 8], eax
    mov dword [edx + 0x10], ebx
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_910
.branch_936:
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
