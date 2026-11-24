bits 32

; Audio/library operation at retail campaign 0x2bf50; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_library_2bf50:
.branch_0:
    push ecx
    sub esp, 8
    mov ecx, eax
    mov dword [esp + 4], edx
    mov dword [esp], ebx
    pushfd
    pop eax
    cli
    mov ebx, eax
    mov edx, ecx
    mov al, byte [esp + 4]
    out dx, al
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    mov al, byte [esp]
    lea edx, [ecx + 1]
    out dx, al
    mov eax, ebx
    push eax
    popfd
    mov ebx, 0x23
.branch_3b:
    mov edx, ecx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub ebx, 7
    sub eax, eax
    in al, dx
    test ebx, ebx
    jg short .branch_3b
    add esp, 8
    pop ecx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push esi
    mov esi, eax
    mov ecx, edx
    cmp dword [STATE_26AC], 0
    je short .branch_85
    mov eax, dword [STATE_26A4]
    mov edx, esi
    mov ebx, ecx
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_8a
.branch_85:
    mov eax, 0x388
.branch_8a:
    mov edx, esi
    mov ebx, ecx
    call .branch_0
    pop esi
    pop ecx
    pop ebx
    ret
    nop
.branch_98:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    mov esi, eax
    lea edi, [eax*4]
    add edi, eax
    shl edi, 3
    mov eax, dword [edi + STATE_EF8D8]
    cmp eax, 9
    jne short .branch_db
    mov ecx, dword [edi + STATE_EF8D0]
    mov cl, byte [nosplit ecx*2 + STATE_27F0]
    and ecx, strict dword 0xff
    cmp ecx, dword [edi + STATE_EF8E4]
    je near .branch_4e6
    jmp short .branch_fb
.branch_db:
    lea ecx, [eax*4]
    sub ecx, eax
    shl ecx, 4
    mov edx, dword [edi + STATE_EF8E4]
    mov ecx, dword [ecx + STATE_EF44C]
    cmp ecx, edx
    je near .branch_4e6
.branch_fb:
    mov dword [edi + STATE_EF8E4], ecx
    mov edi, ecx
    shl ecx, 2
    sub ecx, edi
    shl ecx, 2
    sub ecx, edi
    add ecx, strict dword STATE_28F0
    mov eax, dword [esi*8 + STATE_2004]
    xor ebx, ebx
    mov bl, byte [eax + STATE_204C]
    mov dword [esp], ebx
    mov bl, byte [ecx + 2]
    and bl, 0x3f
    mov edi, 0x3f
    and ebx, strict dword 0xff
    sub edi, ebx
    mov dword [eax*4 + STATE_EF3F4], edi
    mov bl, byte [ecx + 2]
    and bl, 0xc0
    mov ebp, dword [STATE_26AC]
    and ebx, strict dword 0xff
    lea edi, [esi + 0xa0]
    mov dword [eax*4 + STATE_EF22C], ebx
    test ebp, ebp
    je short .branch_177
    mov eax, dword [STATE_26A4]
    mov edx, edi
    xor ebx, ebx
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_17c
.branch_177:
    mov eax, 0x388
.branch_17c:
    mov edx, edi
    xor ebx, ebx
    call .branch_0
    mov eax, dword [STATE_26AC]
    lea edi, [esi + 0xb0]
    test eax, eax
    je short .branch_1a9
    mov eax, dword [STATE_26A4]
    mov edx, edi
    xor ebx, ebx
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_1ae
.branch_1a9:
    mov eax, 0x388
.branch_1ae:
    mov edx, edi
    xor ebx, ebx
    call .branch_0
    mov edi, dword [esp]
    mov edx, dword [STATE_26AC]
    add edi, strict dword 0x80
    test edx, edx
    je short .branch_1e7
    mov ebx, 0xff
    mov eax, dword [STATE_26A4]
    mov edx, edi
    call .branch_0
    mov ebx, 0xff
    mov eax, dword [STATE_26A8]
    jmp short .branch_1f1
.branch_1e7:
    mov eax, 0x388
    mov ebx, 0xff
.branch_1f1:
    mov edx, edi
    call .branch_0
    mov edi, dword [esp]
    mov ebx, dword [STATE_26AC]
    movzx ebp, byte [ecx + 4]
    add edi, 0x60
    test ebx, ebx
    je short .branch_221
    mov eax, dword [STATE_26A4]
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_226
.branch_221:
    mov eax, 0x388
.branch_226:
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov ebp, dword [esp]
    mov eax, dword [STATE_26AC]
    movzx edi, byte [ecx + 6]
    add ebp, strict dword 0x80
    test eax, eax
    je short .branch_25a
    mov eax, dword [STATE_26A4]
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_25f
.branch_25a:
    mov eax, 0x388
.branch_25f:
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov edi, dword [esp]
    mov edx, dword [STATE_26AC]
    movzx ebp, byte [ecx]
    add edi, 0x20
    test edx, edx
    je short .branch_290
    mov eax, dword [STATE_26A4]
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_295
.branch_290:
    mov eax, 0x388
.branch_295:
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov ebp, dword [esp]
    mov ebx, dword [STATE_26AC]
    movzx edi, byte [ecx + 8]
    add ebp, strict dword 0xe0
    test ebx, ebx
    je short .branch_2ca
    mov eax, dword [STATE_26A4]
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_2cf
.branch_2ca:
    mov eax, 0x388
.branch_2cf:
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov edi, dword [esp]
    mov eax, dword [STATE_26AC]
    movzx ebp, byte [ecx + 2]
    add edi, 0x40
    test eax, eax
    je short .branch_300
    mov eax, dword [STATE_26A4]
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_305
.branch_300:
    mov eax, 0x388
.branch_305:
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    add esi, strict dword 0xc0
    mov edx, dword [STATE_26B0]
    mov edi, dword [esi*8 + STATE_1A08]
    test edx, edx
    je short .branch_350
    mov al, byte [ecx + 0xa]
    and al, 0xf
    xor ebx, ebx
    or al, 0x20
    mov edx, esi
    mov bl, al
    mov eax, dword [STATE_26A4]
    call .branch_0
    mov al, byte [ecx + 0xa]
    and al, 0xf
    xor ebx, ebx
    or al, 0x10
    mov edx, esi
    mov bl, al
    mov eax, dword [STATE_26A8]
    jmp short .branch_35c
.branch_350:
    mov eax, 0x388
    xor ebx, ebx
    mov edx, esi
    mov bl, byte [ecx + 0xa]
.branch_35c:
    call .branch_0
    mov al, byte [ecx + 3]
    movzx esi, byte [edi + STATE_204C]
    and al, 0x3f
    mov ebx, 0x3f
    and eax, strict dword 0xff
    sub ebx, eax
    mov dword [edi*4 + STATE_EF3F4], ebx
    mov bl, byte [ecx + 3]
    and bl, 0xc0
    and ebx, strict dword 0xff
    mov dword [edi*4 + STATE_EF22C], ebx
    mov ebx, dword [STATE_26AC]
    lea edi, [esi + 0x40]
    test ebx, ebx
    je short .branch_3bd
    mov ebx, 0x3f
    mov eax, dword [STATE_26A4]
    mov edx, edi
    call .branch_0
    mov ebx, 0x3f
    mov eax, dword [STATE_26A8]
    jmp short .branch_3c7
.branch_3bd:
    mov eax, 0x388
    mov ebx, 0x3f
.branch_3c7:
    mov edx, edi
    call .branch_0
    mov ebp, dword [STATE_26AC]
    lea edi, [esi + 0x80]
    test ebp, ebp
    je short .branch_3fb
    mov ebx, 0xff
    mov eax, dword [STATE_26A4]
    mov edx, edi
    call .branch_0
    mov ebx, 0xff
    mov eax, dword [STATE_26A8]
    jmp short .branch_405
.branch_3fb:
    mov eax, 0x388
    mov ebx, 0xff
.branch_405:
    mov edx, edi
    call .branch_0
    mov eax, dword [STATE_26AC]
    lea edi, [esi + 0x60]
    movzx ebp, byte [ecx + 5]
    test eax, eax
    je short .branch_431
    mov eax, dword [STATE_26A4]
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_436
.branch_431:
    mov eax, 0x388
.branch_436:
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov edx, dword [STATE_26AC]
    lea ebp, [esi + 0x80]
    movzx edi, byte [ecx + 7]
    test edx, edx
    je short .branch_468
    mov eax, dword [STATE_26A4]
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_46d
.branch_468:
    mov eax, 0x388
.branch_46d:
    mov edx, ebp
    mov ebx, edi
    call .branch_0
    mov ebx, dword [STATE_26AC]
    lea edi, [esi + 0x20]
    movzx ebp, byte [ecx + 1]
    test ebx, ebx
    je short .branch_49c
    mov eax, dword [STATE_26A4]
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_4a1
.branch_49c:
    mov eax, 0x388
.branch_4a1:
    mov edx, edi
    mov ebx, ebp
    call .branch_0
    add esi, strict dword 0xe0
    mov cl, byte [ecx + 9]
    mov edi, dword [STATE_26AC]
    and ecx, strict dword 0xff
    test edi, edi
    je short .branch_4d8
    mov eax, dword [STATE_26A4]
    mov edx, esi
    mov ebx, ecx
    call .branch_0
    mov eax, dword [STATE_26A8]
    jmp short .branch_4dd
.branch_4d8:
    mov eax, 0x388
.branch_4dd:
    mov edx, esi
    mov ebx, ecx
    call .branch_0
.branch_4e6:
    add esp, 4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_4f0:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ecx, eax
    lea ebx, [eax*4]
    add eax, ebx
    shl eax, 3
    mov edi, dword [eax + STATE_EF8D8]
    lea ebx, [edi*4]
    sub ebx, edi
    shl ebx, 4
    mov eax, dword [eax + STATE_EF8D4]
    add eax, dword [ebx + STATE_EF470]
    cmp eax, 0x7f
    jg short .branch_52c
    mov eax, 0x7f
.branch_52c:
    mov esi, dword [ecx*8 + STATE_2008]
    lea edx, [esi*4]
    or al, 0x80
    mov ecx, dword [edx + STATE_EF3F4]
    imul ecx, eax
    lea eax, [edi*4]
    sub eax, edi
    shl eax, 4
    imul ecx, dword [eax + STATE_EF45C]
    mov ebp, dword [STATE_26AC]
    shr ecx, 0xf
    test ebp, ebp
    jne short .branch_581
    xor cl, 0x3f
    mov eax, dword [edx + STATE_EF22C]
    xor edx, edx
    mov ebx, ecx
    mov dl, byte [esi + STATE_204C]
    or ebx, eax
    mov eax, 0x388
    jmp short .branch_5f6
.branch_581:
    mov edx, dword [eax + STATE_EF464]
    mov ebx, ecx
    cmp edx, 0x40
    jge short .branch_596
    mov ebx, edx
    imul ebx, ecx
    shr ebx, 6
.branch_596:
    mov eax, dword [STATE_26A4]
    xor bl, 0x3f
    xor edx, edx
    mov ebp, dword [esi*4 + STATE_EF22C]
    mov dl, byte [esi + STATE_204C]
    or ebx, ebp
    add edx, 0x40
    call .branch_0
    lea eax, [edi*4]
    sub eax, edi
    shl eax, 4
    mov edx, dword [eax + STATE_EF464]
    mov ebx, ecx
    cmp edx, 0x40
    jle short .branch_5dd
    mov ebx, 0x7f
    sub ebx, edx
    imul ebx, ecx
    shr ebx, 6
.branch_5dd:
    mov eax, dword [STATE_26A8]
    xor bl, 0x3f
    xor edx, edx
    mov ebp, dword [esi*4 + STATE_EF22C]
    mov dl, byte [esi + STATE_204C]
    or ebx, ebp
.branch_5f6:
    add edx, 0x40
    call .branch_0
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_608:
    push ebx
    push ecx
    push edx
    push esi
    mov edx, dword [STATE_EF43C]
    test edx, edx
    je short .branch_644
    mov esi, dword [edx + 8]
    push 4
    lea eax, [esi*4]
    mov ebx, STATE_EF440
    add eax, esi
    xor ecx, ecx
    shl eax, 3
    mov edx, STATE_EF43C
    add eax, strict dword STATE_EF8C4
    call FUNCTION_2DC08
    mov eax, esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_644:
    mov eax, 0xffffffff
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    mov ebx, eax
    shl eax, 2
    sub eax, ebx
    shl eax, 4
    mov eax, dword [eax + STATE_EF444]
    test eax, eax
    je short .branch_675
.branch_665:
    cmp edx, dword [eax + 0xc]
    jne short .branch_66f
    mov eax, dword [eax + 8]
    pop ebx
    ret
.branch_66f:
    mov eax, dword [eax]
    test eax, eax
    jne short .branch_665
.branch_675:
    mov eax, 0xffffffff
    pop ebx
    ret
.branch_67c:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov esi, eax
    shl eax, 2
    add eax, esi
    shl eax, 3
    mov edx, dword [eax + STATE_EF8D8]
    cmp edx, 9
    jne short .branch_6af
    mov ecx, dword [eax + STATE_EF8D0]
    mov cl, byte [nosplit ecx*2 + STATE_27F1]
    and ecx, strict dword 0xff
    jmp short .branch_6b5
.branch_6af:
    mov ecx, dword [eax + STATE_EF8D0]
.branch_6b5:
    lea ebx, [edx*4]
    sub ebx, edx
    shl ebx, 4
    mov eax, dword [ebx + STATE_EF454]
    add eax, dword [ebx + STATE_EF46C]
    sub eax, 0xc
    add ecx, eax
    cmp ecx, 0x5f
    jle short .branch_6dc
    mov ecx, 0x5f
.branch_6dc:
    test ecx, ecx
    jge short .branch_6e2
    xor ecx, ecx
.branch_6e2:
    lea eax, [edx*4]
    sub eax, edx
    shl eax, 4
    mov edi, dword [eax + STATE_EF458]
    mov eax, dword [ecx*4 + STATE_EF274]
    mov dword [esp + 8], eax
    lea eax, [edi*4]
    sub eax, edi
    mov edx, dword [ecx*4 + STATE_EF744]
    shl eax, 4
    mov ebx, dword [esp + 8]
    mov ebp, dword [eax + edx*4 + STATE_2060]
    lea eax, [esi*4]
    mov ebx, dword [ebx*4 + STATE_2660]
    add eax, esi
    mov dword [esp + 4], edx
    or ebx, ebp
    mov edx, dword [eax*8 + STATE_EF8E8]
    mov dword [eax*8 + STATE_EF8DC], ebx
    lea eax, [esi + 0xb0]
    or ebx, edx
    mov dword [esp], eax
    lea edx, [esi + 0xa0]
    mov ebp, ebx
    mov eax, dword [STATE_26AC]
    sar ebp, 8
    test eax, eax
    jne short .branch_779
    mov eax, 0x388
    call .branch_0
    mov eax, 0x388
    mov edx, dword [esp]
    mov ebx, ebp
    jmp near .branch_818
.branch_779:
    mov eax, dword [STATE_26A4]
    call .branch_0
    mov edx, dword [esp]
    mov eax, dword [STATE_26A4]
    mov ebx, ebp
    add edi, 5
    call .branch_0
    cmp edi, 0x1f
    jle short .branch_7b9
    sub edi, 0x20
    cmp ecx, 0x5f
    jge short .branch_7b9
    mov eax, dword [ecx*4 + STATE_EF748]
    mov dword [esp + 4], eax
    mov eax, dword [ecx*4 + STATE_EF278]
    inc ecx
    mov dword [esp + 8], eax
.branch_7b9:
    lea eax, [edi*4]
    sub eax, edi
    mov edx, dword [esp + 4]
    shl eax, 4
    mov ecx, dword [esp + 8]
    mov ebx, dword [eax + edx*4 + STATE_2060]
    lea eax, [esi*4]
    mov ecx, dword [ecx*4 + STATE_2660]
    add eax, esi
    lea edx, [esi + 0xa0]
    or ecx, ebx
    mov edi, dword [eax*8 + STATE_EF8E8]
    mov dword [eax*8 + STATE_EF8E0], ecx
    or ecx, edi
    mov eax, dword [STATE_26A8]
    mov ebx, ecx
    call .branch_0
    mov eax, dword [STATE_26A8]
    mov ebx, ecx
    lea edx, [esi + 0xb0]
    sar ebx, 8
.branch_818:
    call .branch_0
    add esp, 0xc
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
.branch_828:
    push ebx
    test edx, edx
    jge short .branch_82f
    xor edx, edx
.branch_82f:
    cmp edx, 0x7f
    jl short .branch_839
    mov edx, 0x7f
.branch_839:
    mov ebx, eax
    shl eax, 2
    sub eax, ebx
    shl eax, 4
    mov dword [eax + STATE_EF45C], edx
    mov edx, dword [eax + STATE_EF444]
    test edx, edx
    je short .branch_861
.branch_853:
    mov eax, dword [edx + 8]
    call .branch_4f0
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_853
.branch_861:
    pop ebx
    ret
    nop
    push ebx
    mov ebx, edx
    mov edx, eax
    shl eax, 2
    sub eax, edx
    shl eax, 4
    mov dword [eax + STATE_EF464], ebx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    mov ebx, edx
    mov edx, eax
    shl eax, 2
    sub eax, edx
    shl eax, 4
    mov dword [eax + STATE_EF468], ebx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_894:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov edi, STATE_EF8C4
    xor edx, edx
    xor esi, esi
    xor ebp, ebp
    mov dword [STATE_EF43C], edx
    mov dword [STATE_EF440], edx
.branch_8b1:
    mov ecx, dword [ebp + STATE_2680]
    test ecx, ecx
    jne short .branch_900
    imul eax, esi, 0x28
    mov dword [eax + STATE_EF8CC], esi
    mov dword [eax + STATE_EF8D0], ecx
    xor edx, edx
    mov dword [eax + STATE_EF8D4], ecx
    mov ebx, STATE_EF43C
    mov dword [eax + STATE_EF8E8], edx
    mov ecx, 0xffffffff
    push edx
    mov dword [eax + STATE_EF8D8], ecx
    mov edx, STATE_EF440
    mov dword [eax + STATE_EF8E4], ecx
    mov ecx, 4
    mov eax, edi
    call FUNCTION_2DBE0
.branch_900:
    add ebp, 4
    inc esi
    add edi, 0x28
    cmp esi, 9
    jl short .branch_8b1
    xor eax, eax
    mov edi, 0x5a
    xor esi, esi
.branch_915:
    add eax, 0x60
    mov dword [eax + STATE_EF3E4], esi
    mov dword [eax + STATE_EF3E8], esi
    mov dword [eax + STATE_EF3EC], esi
    mov dword [eax + STATE_EF3F0], esi
    mov dword [eax + STATE_EF3F4], esi
    mov dword [eax + STATE_EF3F8], esi
    mov dword [eax + STATE_EF3FC], edi
    mov dword [eax + STATE_EF404], esi
    mov dword [eax + STATE_EF40C], esi
    mov dword [eax + STATE_EF410], esi
    mov dword [eax + STATE_EF414], esi
    mov dword [eax + STATE_EF418], esi
    mov dword [eax + STATE_EF41C], esi
    mov dword [eax + STATE_EF420], esi
    mov dword [eax + STATE_EF424], esi
    mov dword [eax + STATE_EF428], esi
    mov dword [eax + STATE_EF42C], edi
    mov dword [eax + STATE_EF434], esi
    mov dword [eax + STATE_EF43C], esi
    mov dword [eax + STATE_EF440], esi
    cmp eax, strict dword 0x300
    jne near .branch_915
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_9a4:
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    sub esp, 0xc
    xor ebx, ebx
    xor ecx, ecx
    mov esi, 0xc
.branch_9b5:
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv esi
    mov dword [ecx + STATE_EF744], edx
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    idiv esi
    add ecx, 4
    inc ebx
    mov dword [ecx + STATE_EF270], eax
    cmp ebx, 0x5f
    jle short .branch_9b5
    mov edx, 1
    mov ecx, 0x30
    mov dword [esp + 8], edx
.branch_9ea:
    fild dword [esp + 8]
    fmul qword [STATE_E30]
    fld qword [STATE_E38]
    call FUNCTION_30E10
    mov ebx, ecx
    xor edx, edx
.branch_a03:
    mov eax, dword [edx*4 + STATE_2060]
    xor ebp, ebp
    mov dword [esp], eax
    mov dword [esp + 4], ebp
    fild qword [esp]
    fmul st1
    add ebx, 4
    call FUNCTION_309D0
    fistp qword [esp]
    mov eax, dword [esp]
    inc edx
    mov dword [ebx + STATE_205C], eax
    cmp edx, 0xc
    jl short .branch_a03
    mov eax, dword [esp + 8]
    fstp st0
    inc eax
    add ecx, 0x30
    mov dword [esp + 8], eax
    cmp eax, 0x1f
    jle short .branch_9ea
    add esp, 0xc
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_a50:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    mov ecx, eax
    mov edx, 0xb0
    mov ebp, 0xa0
    xor edi, edi
    xor esi, esi
    mov dword [esp], edx
.branch_a6c:
    mov ebx, dword [edi + STATE_2680]
    test ebx, ebx
    jne short .branch_acd
    mov eax, ecx
    mov edx, ebp
    call .branch_0
    mov edx, dword [esp]
    mov eax, ecx
    xor ebx, ebx
    call .branch_0
    mov edx, dword [esi + STATE_2004]
    mov dl, byte [edx + STATE_204C]
    and edx, strict dword 0xff
    mov eax, ecx
    xor ebx, ebx
    add edx, strict dword 0xe0
    call .branch_0
    mov edx, dword [esi + STATE_2008]
    mov dl, byte [edx + STATE_204C]
    and edx, strict dword 0xff
    mov eax, ecx
    xor ebx, ebx
    add edx, strict dword 0xe0
    call .branch_0
.branch_acd:
    mov eax, dword [esp]
    add edi, 4
    add esi, 8
    inc eax
    inc ebp
    mov dword [esp], eax
    cmp edi, 0x24
    jne short .branch_a6c
    add esp, 4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_aec:
    push ebx
    push edx
    mov edx, 2
    mov eax, 0x388
    mov ebx, 0x20
    mov dword [STATE_EFA2C], edx
    mov edx, 1
    call .branch_0
    mov eax, 0x388
    mov edx, 8
    xor ebx, ebx
    call .branch_0
    mov eax, 0x388
    mov edx, 0xbd
    xor ebx, ebx
    call .branch_0
    cmp dword [STATE_26B0], 0
    je short .branch_b4c
    mov edx, 5
    mov ebx, 1
    mov eax, dword [STATE_26A8]
    call .branch_0
.branch_b4c:
    cmp dword [STATE_26AC], 0
    je short .branch_b66
    mov eax, dword [STATE_26A4]
    call .branch_a50
    mov eax, dword [STATE_26A8]
    jmp short .branch_b6b
.branch_b66:
    mov eax, 0x388
.branch_b6b:
    call .branch_a50
    pop edx
    pop ebx
    ret
    nop
    push ebx
    push ecx
    push edx
    push esi
    push ebp
    mov ecx, eax
    pushfd
    pop eax
    cli
    mov edx, eax
    mov esi, eax
    test ecx, ecx
    jl short .branch_b8b
    cmp ecx, 9
    jl short .branch_b95
.branch_b8b:
    mov eax, 0xffffffff
    jmp near .branch_c0e
.branch_b95:
    mov ebx, dword [ecx*4 + STATE_2680]
    test ebx, ebx
    je short .branch_bad
    push eax
    popfd
    mov eax, 0xfffffffe
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_bad:
    mov edx, ecx
    lea eax, [edx*4]
    add eax, edx
    shl eax, 3
    cmp dword [eax + STATE_EF8E8], strict dword 0x2000
    jne short .branch_bd8
    mov edx, dword [eax + STATE_EF8D0]
    mov eax, dword [eax + STATE_EF8D8]
    call .branch_df0
.branch_bd8:
    mov ebp, 1
    push 4
    mov edx, STATE_EF43C
    lea eax, [ecx*4]
    mov ebx, STATE_EF440
    add eax, ecx
    mov dword [ecx*4 + STATE_2680], ebp
    shl eax, 3
    xor ecx, ecx
    add eax, strict dword STATE_EF8C4
    call FUNCTION_2DC08
    mov eax, esi
    push eax
    popfd
    xor eax, eax
.branch_c0e:
    pop ebp
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    mov edx, eax
    pushfd
    pop eax
    cli
    mov esi, eax
    test edx, edx
    jl short .branch_c28
    cmp edx, 9
    jl short .branch_c32
.branch_c28:
    mov eax, 0xffffffff
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c32:
    lea eax, [edx*4]
    cmp dword [eax + STATE_2680], 0
    jne short .branch_c50
    mov eax, esi
    push eax
    popfd
    mov eax, 0xfffffffe
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_c50:
    xor ecx, ecx
    mov dword [eax + STATE_2680], ecx
    mov eax, edx
    mov ebx, STATE_EF43C
    shl eax, 2
    push ecx
    add eax, edx
    mov ecx, 4
    shl eax, 3
    mov edx, STATE_EF440
    add eax, strict dword STATE_EF8C4
    call FUNCTION_2DBE0
    mov eax, esi
    push eax
    popfd
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push edx
    call .branch_894
    mov edx, 2
    mov eax, 0x388
    mov ebx, 0x20
    mov dword [STATE_EFA2C], edx
    mov edx, 1
    call .branch_0
    mov eax, 0x388
    mov edx, 8
    xor ebx, ebx
    call .branch_0
    mov eax, 0x388
    mov edx, 0xbd
    xor ebx, ebx
    call .branch_0
    cmp dword [STATE_26B0], 0
    je short .branch_ced
    mov edx, 5
    mov ebx, 1
    mov eax, dword [STATE_26A8]
    call .branch_0
.branch_ced:
    cmp dword [STATE_26AC], 0
    je short .branch_d07
    mov eax, dword [STATE_26A4]
    call .branch_a50
    mov eax, dword [STATE_26A8]
    jmp short .branch_d0c
.branch_d07:
    mov eax, 0x388
.branch_d0c:
    call .branch_a50
    cmp dword [STATE_26B0], 0
    je short .branch_d2b
    mov edx, 5
    mov eax, dword [STATE_26A8]
    xor ebx, ebx
    call .branch_0
.branch_d2b:
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    push edi
    sub esp, 0x18
    xor edx, edx
    mov ecx, 0x388
    mov dword [STATE_26AC], edx
    mov dword [STATE_26B0], edx
    mov dword [STATE_26A4], ecx
    mov dword [STATE_26A8], ecx
    test eax, eax
    jbe short .branch_d7a
    cmp eax, 1
    jne near .branch_dd6
    mov edx, 0x38a
    mov dword [STATE_26B0], eax
    mov dword [STATE_26AC], eax
    mov dword [STATE_26A8], edx
    jmp short .branch_dd6
.branch_d7a:
    mov eax, esp
    call FUNCTION_275D8
    test eax, eax
    jne short .branch_dd6
    mov ebx, dword [esp + 4]
    cmp ebx, 4
    jb short .branch_d97
    jbe short .branch_d9e
    cmp ebx, 6
    je short .branch_d9e
    jmp short .branch_dd6
.branch_d97:
    cmp ebx, 2
    je short .branch_dbc
    jmp short .branch_dd6
.branch_d9e:
    mov edi, 1
    mov eax, dword [esp]
    mov dword [STATE_26B0], edi
    mov dword [STATE_26A4], eax
    add eax, 2
    mov dword [STATE_26AC], edi
    jmp short .branch_dd1
.branch_dbc:
    mov eax, dword [esp]
    mov edx, 1
    mov dword [STATE_26A4], eax
    add eax, ebx
    mov dword [STATE_26AC], edx
.branch_dd1:
    mov dword [STATE_26A8], eax
.branch_dd6:
    call .branch_9a4
    call .branch_894
    call .branch_aec
    xor eax, eax
    add esp, 0x18
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
.branch_df0:
    push ecx
    push esi
    push edi
    push ebp
    mov edi, eax
    cmp eax, 9
    jg near .branch_edc
    shl eax, 2
    sub eax, edi
    shl eax, 4
    mov eax, dword [eax + STATE_EF444]
    test eax, eax
    je short .branch_e21
.branch_e11:
    cmp edx, dword [eax + 0xc]
    jne short .branch_e1b
    mov ecx, dword [eax + 8]
    jmp short .branch_e26
.branch_e1b:
    mov eax, dword [eax]
    test eax, eax
    jne short .branch_e11
.branch_e21:
    mov ecx, 0xffffffff
.branch_e26:
    mov ebp, ecx
    cmp ecx, -1
    je near .branch_edc
    lea esi, [ecx*4]
    mov edx, dword [STATE_26AC]
    add esi, ecx
    xor eax, eax
    shl esi, 3
    add ecx, strict dword 0xb0
    mov dword [esi + STATE_EF8E8], eax
    test edx, edx
    je short .branch_e7a
    mov eax, dword [STATE_26A4]
    xor ebx, ebx
    mov edx, ecx
    mov bl, byte [esi + STATE_EF8DD]
    call .branch_0
    mov eax, dword [STATE_26A8]
    xor ebx, ebx
    mov edx, ecx
    mov bl, byte [esi + STATE_EF8E1]
    jmp short .branch_e89
.branch_e7a:
    mov eax, 0x388
    xor ebx, ebx
    mov edx, ecx
    mov bl, byte [esi + STATE_EF8DD]
.branch_e89:
    call .branch_0
    lea eax, [edi*4]
    sub eax, edi
    mov edx, STATE_EF444
    shl eax, 4
    push 4
    add edx, eax
    lea eax, [ebp*4]
    mov esi, STATE_EF8C4
    add eax, ebp
    mov ecx, ebp
    shl eax, 3
    xor ecx, ebp
    add esi, eax
    lea ebx, [edx + 4]
    mov eax, esi
    call FUNCTION_2DC08
    push 0
    mov edx, STATE_EF440
    mov ebx, STATE_EF43C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
.branch_edc:
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
    lea eax, [byte eax + 0]
    push ebp
    mov ebp, esp
    push ecx
    push esi
    push edi
    sub esp, 4
    mov ecx, eax
    mov dword [ebp - 0x10], edx
    mov edi, ebx
    cmp eax, 9
    jg near .branch_fa9
    test ebx, ebx
    jne short .branch_f0b
    call .branch_df0
    jmp near .branch_fa9
.branch_f0b:
    call .branch_608
    mov esi, eax
    cmp eax, -1
    jne short .branch_f3c
    mov edx, dword [STATE_EF5F4]
    test edx, edx
    je short .branch_f37
    mov eax, 9
    mov edx, dword [edx + 0xc]
    xor ebx, ebx
    call .branch_df0
    call .branch_608
    mov esi, eax
.branch_f37:
    cmp esi, -1
    je short .branch_fa9
.branch_f3c:
    lea eax, [esi*4]
    lea edx, [esi + eax]
    mov eax, dword [ebp - 0x10]
    shl edx, 3
    mov ebx, 0x2000
    mov dword [edx + STATE_EF8D0], eax
    push 0
    mov dword [edx + STATE_EF8D8], ecx
    lea eax, [ecx*4]
    mov dword [edx + STATE_EF8E8], ebx
    sub eax, ecx
    mov ebx, STATE_EF444
    shl eax, 4
    mov dword [edx + STATE_EF8D4], edi
    add ebx, eax
    mov eax, STATE_EF8C4
    lea ecx, [ebx + 4]
    add eax, edx
    mov edx, ecx
    mov ecx, 4
    call FUNCTION_2DBE0
    mov eax, esi
    call .branch_98
    mov eax, esi
    call .branch_4f0
    mov eax, esi
    call .branch_67c
.branch_fa9:
    lea esp, [ebp - 0xc]
    pop edi
    pop esi
    pop ecx
    pop ebp
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    push esi
    lea esi, [eax*4]
    sub esi, eax
    shl esi, 4
    mov edx, dword [esi + STATE_EF444]
    mov ecx, eax
    test edx, edx
    je short .branch_feb
.branch_fd0:
    mov edx, dword [esi + STATE_EF444]
    mov eax, ecx
    xor ebx, ebx
    mov edx, dword [edx + 0xc]
    call .branch_df0
    cmp dword [esi + STATE_EF444], 0
    jne short .branch_fd0
.branch_feb:
    call .branch_aec
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ecx
    push esi
    push edi
    mov esi, eax
    mov edi, ebx
    cmp eax, 9
    jg near .branch_10b5
    lea ebx, [eax*4]
    sub ebx, eax
    shl ebx, 4
    cmp edx, 0x5e
    jb short .branch_1033
    jbe short .branch_105c
    cmp edx, 0x79
    jb near .branch_10b5
    jbe near .branch_1096
    cmp edx, 0x7b
    je short .branch_1066
    pop edi
    pop esi
    pop ecx
    ret
.branch_1033:
    cmp edx, 7
    jb near .branch_10b5
    jbe short .branch_1047
    cmp edx, 0xa
    je short .branch_1052
    pop edi
    pop esi
    pop ecx
    ret
.branch_1047:
    mov edx, edi
    call .branch_828
    pop edi
    pop esi
    pop ecx
    ret
.branch_1052:
    mov dword [ebx + STATE_EF464], edi
    pop edi
    pop esi
    pop ecx
    ret
.branch_105c:
    mov dword [ebx + STATE_EF468], edi
    pop edi
    pop esi
    pop ecx
    ret
.branch_1066:
    mov edx, dword [ebx + STATE_EF444]
    mov ecx, ebx
    test edx, edx
    je short .branch_108d
.branch_1072:
    mov edx, dword [ecx + STATE_EF444]
    mov eax, esi
    xor ebx, ebx
    mov edx, dword [edx + 0xc]
    call .branch_df0
    cmp dword [ecx + STATE_EF444], 0
    jne short .branch_1072
.branch_108d:
    call .branch_aec
    pop edi
    pop esi
    pop ecx
    ret
.branch_1096:
    call .branch_894
    mov edx, 0x5a
    mov eax, esi
    xor ecx, ecx
    call .branch_828
    mov dword [ebx + STATE_EF464], ecx
    mov dword [ebx + STATE_EF468], ecx
.branch_10b5:
    pop edi
    pop esi
    pop ecx
    ret
    lea eax, [byte eax + 0]
    push ebx
    mov ebx, edx
    cmp eax, 9
    jg short .branch_10d4
    mov edx, eax
    shl eax, 2
    sub eax, edx
    shl eax, 4
    mov dword [eax + STATE_EF44C], ebx
.branch_10d4:
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ecx
    cmp eax, 9
    jg short .branch_113f
    shl ebx, 8
    add ebx, edx
    mov edx, eax
    shl eax, 2
    sub eax, edx
    mov edx, dword [STATE_EFA2C]
    imul edx, ebx
    shl eax, 4
    mov dword [eax + STATE_EF450], ebx
    mov ebx, edx
    shr edx, 9
    shr ebx, 0xe
    and edx, 0x1f
    mov dword [eax + STATE_EF454], ebx
    mov ebx, dword [STATE_EFA2C]
    mov ecx, dword [eax + STATE_EF454]
    mov dword [eax + STATE_EF458], edx
    sub ecx, ebx
    mov edx, dword [eax + STATE_EF444]
    mov dword [eax + STATE_EF454], ecx
    test edx, edx
    je short .branch_113f
.branch_1131:
    mov eax, dword [edx + 8]
    call .branch_67c
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_1131
.branch_113f:
    pop ecx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    push esi
    mov eax, STATE_E40
    call FUNCTION_2F490
    test eax, eax
    jne near .branch_121f
    mov eax, 0x388
    mov edx, 4
    mov ebx, 0x60
    call .branch_0
    mov eax, 0x388
    mov edx, 4
    mov ebx, 0x80
    call .branch_0
    mov edx, 0x388
    mov ebx, 0xff
    sub eax, eax
    in al, dx
    mov ecx, eax
    mov eax, edx
    mov edx, 2
    call .branch_0
    mov eax, 0x388
    mov edx, 4
    mov ebx, 0x21
    call .branch_0
    mov ebx, 0x64
    mov esi, 0x388
.branch_11bb:
    mov edx, esi
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub eax, eax
    in al, dx
    sub ebx, 5
    sub eax, eax
    in al, dx
    test ebx, ebx
    jg short .branch_11bb
    mov edx, 0x388
    mov ebx, 0x60
    sub eax, eax
    in al, dx
    mov esi, eax
    mov eax, edx
    mov edx, 4
    call .branch_0
    mov eax, 0x388
    mov edx, 4
    mov ebx, 0x80
    call .branch_0
    test cl, 0xe0
    jne short .branch_121f
    and esi, strict dword 0xe0
    cmp esi, strict dword 0xc0
    jne short .branch_121f
    mov eax, 1
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_121f:
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
