bits 32

; Audio/library operation at retail campaign 0x29ebd; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_dispatch_29ebd:
; 10 symbolic dispatch code pointers
    dd CODE_BASE + .branch_7e
    dd CODE_BASE + .branch_88
    dd CODE_BASE + .branch_b7
    dd CODE_BASE + .branch_c1
    dd CODE_BASE + .branch_c1
    dd CODE_BASE + .branch_c1
    dd CODE_BASE + .branch_ee
    dd CODE_BASE + .branch_ff
    dd CODE_BASE + .branch_c1
    dd CODE_BASE + .branch_128
.branch_28:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov ecx, eax
    cmp dword [eax + 0x14], 0
    jbe short .branch_70
    add dword [eax + 0x1c], strict dword 0x8000
    mov ah, byte [eax + 0x2f]
    add ah, 0x80
    mov edi, dword [ecx + 0x14]
    mov byte [ecx + 0x2f], ah
    cmp edi, strict dword 0x8000
    jae short .branch_58
    mov eax, edi
    jmp short .branch_5d
.branch_58:
    mov eax, 0x8000
.branch_5d:
    mov ebp, dword [ecx + 0x14]
    mov dword [ecx + 0x20], eax
    sub ebp, eax
    mov eax, dword [ecx + 0x20]
    mov dword [ecx + 0x14], ebp
    jmp near .branch_1c5
.branch_70:
    mov ebx, dword [eax + 8]
    mov dword [eax + 0x30], 1
    xor edi, edi
    jmp short .branch_c3
.branch_7e:
    mov dword [ecx + 0x30], edi
.branch_81:
    mov edi, 1
    jmp short .branch_c3
.branch_88:
    xor eax, eax
    mov al, byte [ebx]
    mov edx, 0x10000
    shl eax, 8
    sub edx, eax
    mov eax, 0xf424000
    mov dword [esp], edx
    xor edx, edx
    div dword [esp]
    sub esi, 2
    movzx ebp, byte [ebx + 1]
    add ebx, 2
    mov edx, eax
    test ebp, ebp
    je short .branch_81
.branch_b3:
    add ebx, esi
    jmp short .branch_c3
.branch_b7:
    mov edi, 1
    mov edx, dword [ecx + 0x24]
    jmp short .branch_c3
.branch_c1:
    mov ebx, eax
.branch_c3:
    test edi, edi
    jne near .branch_17b
    mov esi, dword [ebx + 1]
    movzx ebp, byte [ebx]
    and esi, strict dword 0xffffff
    add ebx, 4
    cmp ebp, 9
    ja near .branch_16a
    lea eax, [ebx + esi]
    jmp dword cs:[ebp*4 + CODE_29EBD]
.branch_ee:
    mov bx, word [ebx]
    and ebx, strict dword 0xffff
    mov dword [ecx + 0xc], eax
    mov dword [ecx + 0x10], ebx
    jmp short .branch_c1
.branch_ff:
    mov ebp, dword [ecx + 0x10]
    mov ebx, eax
    test ebp, ebp
    jbe short .branch_c3
    mov eax, dword [ecx + 0xc]
    test eax, eax
    je short .branch_c3
    mov ebx, eax
    cmp ebp, strict dword 0xffff
    jae short .branch_c3
    lea eax, [ebp - 1]
    mov dword [ecx + 0x10], eax
    test eax, eax
    jne short .branch_c3
    mov dword [ecx + 0xc], edi
    jmp short .branch_c3
.branch_128:
    mov edx, dword [ebx]
    movzx ebp, byte [ebx + 5]
    xor eax, eax
    mov dword [esp + 4], ebp
    movzx ebp, word [ebx + 6]
    mov al, byte [ebx + 4]
    mov dword [esp + 8], ebp
    cmp eax, 8
    jne near .branch_b3
    mov ebp, dword [esp + 4]
    cmp ebp, 1
    jne near .branch_b3
    cmp dword [esp + 8], 0
    jne near .branch_b3
    mov edi, ebp
    add ebx, 0xc
    jmp near .branch_c3
.branch_16a:
    mov edi, 1
    mov dword [ecx + 0x30], 0
    jmp near .branch_c3
.branch_17b:
    cmp dword [ecx + 0x30], 0
    je short .branch_1cb
    lea eax, [ebx + esi]
    mov ebp, dword [ecx + 0x18]
    mov dword [ecx + 8], eax
    mov eax, edx
    imul eax, ebp
    mov dword [ecx + 0x1c], ebx
    mov dword [ecx + 0x24], edx
    mov ebx, dword [STATE_EEBF4]
    xor edx, edx
    div ebx
    mov dword [ecx + 0x2c], 0
    mov dword [ecx + 0x28], eax
    cmp esi, strict dword 0x8000
    jae short .branch_1b5
    mov eax, esi
    jmp short .branch_1ba
.branch_1b5:
    mov eax, 0x8000
.branch_1ba:
    mov dword [ecx + 0x20], eax
    sub esi, eax
    mov eax, dword [ecx + 0x20]
    mov dword [ecx + 0x14], esi
.branch_1c5:
    shl eax, 0x10
    mov dword [ecx + 0x20], eax
.branch_1cb:
    add esp, 0xc
    jmp near FUNCTION_29AA7
.branch_1d3:
    push ebp
    mov ebp, esp
    push esi
    push edi
    sub esp, 4
    push eax
    push edx
    mov edi, ebx
    mov ebx, ecx
    cmp dword [STATE_1F6C], 0
    jne short .branch_1ff
    mov ecx, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ecx
    jmp near .branch_352
.branch_1ff:
    mov eax, dword [ebp + 0xc]
    call FUNCTION_29A5A
    mov edx, eax
    mov esi, eax
    test eax, eax
    jne short .branch_224
    mov ebx, 3
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ebx
    jmp near .branch_352
.branch_224:
    mov ecx, dword [ebp - 0x10]
    xor eax, eax
    mov ax, word [ecx + 0x14]
    mov dword [ebp - 0xc], eax
    mov dword [edx + 0xc], 0
    mov eax, ecx
    mov ecx, dword [ebp - 0xc]
    mov dword [edx + 0x10], 0
    add eax, ecx
    mov dword [edx + 8], eax
    mov eax, dword [ebp - 0x14]
    mov dword [edx + 0x14], 0
    call FUNCTION_2F5D0
    mov dword [edx + 0x18], eax
    mov eax, edx
    mov ecx, 0x10
    call .branch_28
    mov dword [edx], 0
    lea eax, [edx + 0x34]
    mov dword [edx + 4], 0
    mov edx, 1
    call FUNCTION_23A61
    cmp edi, strict dword 0xff
    jge short .branch_28c
    mov eax, edi
    jmp short .branch_291
.branch_28c:
    mov eax, 0xff
.branch_291:
    test eax, eax
    jge short .branch_299
    xor eax, eax
    jmp short .branch_2aa
.branch_299:
    cmp edi, strict dword 0xff
    jge short .branch_2a5
    mov eax, edi
    jmp short .branch_2aa
.branch_2a5:
    mov eax, 0xff
.branch_2aa:
    sar eax, 4
    mov dword [esi + 0x7c], eax
    cmp ebx, strict dword 0xff
    jge short .branch_2bc
    mov eax, ebx
    jmp short .branch_2c1
.branch_2bc:
    mov eax, 0xff
.branch_2c1:
    test eax, eax
    jge short .branch_2c9
    xor eax, eax
    jmp short .branch_2da
.branch_2c9:
    cmp ebx, strict dword 0xff
    jge short .branch_2d5
    mov eax, ebx
    jmp short .branch_2da
.branch_2d5:
    mov eax, 0xff
.branch_2da:
    sar eax, 4
    mov edi, dword [ebp + 8]
    mov dword [esi + 0x80], eax
    cmp edi, strict dword 0xff
    jge short .branch_2f2
    mov eax, edi
    jmp short .branch_2f7
.branch_2f2:
    mov eax, 0xff
.branch_2f7:
    test eax, eax
    jge short .branch_2ff
    xor eax, eax
    jmp short .branch_30e
.branch_2ff:
    mov eax, dword [ebp + 8]
    cmp eax, strict dword 0xff
    jl short .branch_30e
    mov eax, 0xff
.branch_30e:
    sar eax, 4
    mov edx, STATE_1F98
    mov dword [esi + 0x84], eax
    mov eax, dword [ebp + 0xc]
    mov ebx, STATE_1F94
    mov dword [esi + 0x78], eax
    mov eax, dword [ebp + 0x10]
    mov ecx, 4
    mov dword [esi + 0x88], eax
    pushfd
    pop eax
    cli
    push 0
    mov edi, eax
    mov eax, esi
    call FUNCTION_2DBE0
    mov eax, edi
    xor edx, edx
    push eax
    popfd
    mov dword [STATE_1FB4], edx
    mov eax, dword [esi + 0x74]
.branch_352:
    lea esp, [ebp - 8]
    pop edi
    pop esi
    pop ebp
    ret 0xc
    push esi
    push edi
    push ebp
    mov esi, eax
    cmp dword [STATE_1F6C], 0
    jne short .branch_37e
    mov esi, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], esi
    jmp near .branch_3ef
.branch_37e:
    test ecx, ecx
    jge short .branch_387
    neg ecx
    add ebx, 0x10
.branch_387:
    cmp ecx, strict dword 0xff
    jge short .branch_393
    mov eax, ecx
    jmp short .branch_398
.branch_393:
    mov eax, 0xff
.branch_398:
    test eax, eax
    jge short .branch_3a0
    xor eax, eax
    jmp short .branch_3b1
.branch_3a0:
    cmp ecx, strict dword 0xff
    jge short .branch_3ac
    mov eax, ecx
    jmp short .branch_3b1
.branch_3ac:
    mov eax, 0xff
.branch_3b1:
    and ebx, 0x1f
    sar eax, 4
    shl ebx, 5
    movzx edi, byte [nosplit ebx + eax*2 + STATE_EC7EC]
    mov al, byte [nosplit ebx + eax*2 + STATE_EC7ED]
    mov ebx, 0xff
    sub ebx, ecx
    and eax, strict dword 0xff
    test ebx, ebx
    jge short .branch_3db
    xor ebx, ebx
.branch_3db:
    mov ebp, dword [esp + 0x14]
    push ebp
    mov ecx, dword [esp + 0x14]
    push ecx
    push eax
    mov ecx, edi
    mov eax, esi
    call .branch_1d3
.branch_3ef:
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_3f5:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov ebp, dword [STATE_1F68]
    mov edx, eax
    pushfd
    pop eax
    cli
    mov ebx, 0xf
    shl edx, 0x10
    mov dword [esp], eax
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    mov dword [esp + 4], eax
    mov ah, byte [STATE_1F88]
    xor esi, esi
    test ah, 2
    je near .branch_4c8
    mov ebp, dword [STATE_1F68]
    mov dword [esp + 8], esi
.branch_43a:
    mov edi, dword [esp + 8]
    xor edx, edx
    xor ebx, ebx
.branch_442:
    lea eax, [edx - 0x80]
    imul eax, esi
    lea ecx, [edi + ebp]
    sar eax, 0x14
    inc edx
    mov word [ecx + ebx], ax
    add ebx, 2
    cmp edx, strict dword 0x100
    jl short .branch_442
    mov edi, dword [esp + 8]
    mov ecx, dword [esp + 4]
    add edi, strict dword 0x200
    add esi, ecx
    mov dword [esp + 8], edi
    cmp edi, strict dword 0x2000
    jne short .branch_43a
    xor edx, edx
.branch_47c:
    mov eax, dword [STATE_EEBEC]
    mov word [edx + eax], 0
    add edx, 2
    mov word [edx + eax + 0x7ffe], 0xffff
    cmp edx, strict dword 0x8000
    jne short .branch_47c
    xor edx, edx
    mov ecx, edx
    xor eax, eax
    shl ecx, 4
.branch_4a5:
    mov ebx, dword [STATE_EEBEC]
    add eax, 2
    inc edx
    mov word [ebx + eax + 0x6ffe], cx
    add ecx, 0x10
    cmp edx, strict dword 0x1000
    jge near .branch_538
    jmp short .branch_4a5
.branch_4c8:
    mov ebp, dword [STATE_1F68]
    xor edi, edi
.branch_4d0:
    mov ecx, edi
    xor edx, edx
.branch_4d4:
    lea eax, [edx - 0x80]
    imul eax, esi
    mov ebx, dword [STATE_1F64]
    add ebx, ecx
    sar eax, 0x18
    mov byte [edx + ebx], al
    inc edx
    cmp edx, strict dword 0x100
    jl short .branch_4d4
    mov ebx, dword [esp + 4]
    add edi, strict dword 0x100
    add esi, ebx
    cmp edi, strict dword 0x1000
    jne short .branch_4d0
    xor edx, edx
.branch_507:
    mov eax, dword [STATE_EEBF0]
    mov byte [edx + eax], 0
    inc edx
    mov byte [edx + eax + 0x3ff], 0xff
    cmp edx, strict dword 0x400
    jl short .branch_507
    xor edx, edx
.branch_523:
    mov eax, dword [STATE_EEBF0]
    mov byte [edx + eax + 0x380], dl
    inc edx
    cmp edx, strict dword 0x100
    jl short .branch_523
.branch_538:
    mov eax, dword [esp]
    mov dword [STATE_1F68], ebp
    push eax
    popfd
    mov ebp, dword [STATE_1F68]
    jmp near .branch_1cb
.branch_54e:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0xc
    xor edx, edx
    mov ebx, 0xef1
    mov dword [esp + 8], edx
    mov dword [esp + 4], ebx
.branch_566:
    mov eax, dword [esp + 4]
    mov edx, eax
    mov ebx, 0xf
    sar edx, 0x1f
    idiv ebx
    mov ecx, 0x1e0
    mov esi, dword [esp + 8]
    xor edi, edi
    add ecx, esi
    mov dword [esp], eax
    mov ebx, esi
    mov ebp, eax
    imul esi, eax, 0
    jmp short .branch_5df
.branch_58f:
    mov edx, esi
    mov eax, esi
    sar edx, 0x1f
    shl edx, 3
    db 0x1b, 0xc2 ; sbb eax, edx (load-form encoding)
    sar eax, 3
    mov edx, dword [esp]
    sub edx, eax
    mov byte [ebx + STATE_EC7EC], dl
    mov ah, byte [esp]
    mov byte [ecx + STATE_EC7EC], dl
    mov byte [ebx + STATE_EC9CC], ah
    mov byte [ecx + STATE_EC9EC], ah
    sub ecx, 0x20
    mov byte [ebx + STATE_EC7ED], ah
    add ebx, 0x20
    mov byte [ecx + STATE_EC80D], ah
    inc edi
    mov byte [ebx + STATE_EC9AD], dl
    add esi, ebp
    mov byte [ecx + STATE_ECA0D], dl
.branch_5df:
    cmp edi, 7
    jle short .branch_58f
    mov edx, dword [esp + 8]
    mov ebx, dword [esp + 4]
    add edx, 2
    sub ebx, strict dword 0xff
    mov dword [esp + 8], edx
    mov dword [esp + 4], ebx
    cmp edx, 0x20
    jne near .branch_566
    jmp near .branch_1cb
    push ebx
    push edx
    test eax, eax
    jge short .branch_615
    xor edx, edx
    jmp short .branch_617
.branch_615:
    mov edx, eax
.branch_617:
    cmp edx, strict dword 0xff
    jl short .branch_624
    mov edx, 0xff
.branch_624:
    mov dword [STATE_1F74], edx
    shl edx, 8
    mov ebx, 0xff
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
    call .branch_3f5
    pop edx
    pop ebx
    ret
    mov eax, dword [STATE_1F74]
    ret
    mov dword [STATE_1FB0], eax
    ret
    push esi
    push edi
    push ebp
    sub esp, 0xc
    mov ebp, eax
    mov dword [esp + 4], edx
    mov dword [esp + 8], ecx
    cmp dword [STATE_1F6C], 0
    je short .branch_66b
    call .branch_8b3
.branch_66b:
    mov edx, ebx
    shl edx, 3
    add edx, ebx
    shl edx, 2
    mov eax, STATE_1F90
    sub edx, ebx
    xor ecx, ecx
    shl edx, 2
    mov dword [STATE_1FB4], ecx
    call FUNCTION_2308F
    test eax, eax
    je short .branch_6a5
    mov ecx, 4
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ecx
    jmp near .branch_8ac
.branch_6a5:
    test byte [esp + 8], 2
    je short .branch_6b8
    mov eax, STATE_EEBF0
    mov edx, 0x10000
    jmp short .branch_6c2
.branch_6b8:
    mov eax, STATE_EEBF0
    mov edx, 0x800
.branch_6c2:
    call FUNCTION_2308F
    mov edx, dword [STATE_EEBF0]
    mov dword [STATE_EEBEC], edx
    mov dword [STATE_EEC00], edx
    test eax, eax
    je short .branch_6fc
    mov eax, STATE_1F90
    mov ebx, 4
    call FUNCTION_230B4
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ebx
    jmp near .branch_8ac
.branch_6fc:
    mov dword [STATE_1F78], ebx
    mov edi, ebx
    mov dword [STATE_1F94], eax
    shl edi, 3
    mov dword [STATE_1F98], eax
    add edi, ebx
    mov dword [STATE_1F9C], eax
    shl edi, 2
    mov dword [STATE_1FA0], eax
    sub edi, ebx
    xor esi, esi
    shl edi, 2
    jmp short .branch_74c
.branch_729:
    push 0
    mov edx, STATE_1FA0
    mov ebx, STATE_1F9C
    mov eax, dword [STATE_1F90]
    mov ecx, 4
    add eax, esi
    call FUNCTION_2DBE0
    add esi, strict dword 0x8c
.branch_74c:
    cmp esi, edi
    jl short .branch_729
    mov esi, esp
    mov edi, STATE_EEBFC
    mov ebx, 0x2000
    mov eax, 0x100
    add ebx, 0xf
    shr ebx, 4
    int 0x31
    jb short .branch_777
    movzx eax, ax
    shl eax, 4
    mov dword [esi], eax
    mov dword [edi], edx
    sub eax, eax
.branch_777:
    test eax, eax
    je short .branch_790
    mov edi, 4
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], edi
    jmp near .branch_8ac
.branch_790:
    cmp ebp, 1
    jb short .branch_79e
    jbe short .branch_7b7
    cmp ebp, 6
    je short .branch_7cc
    jmp short .branch_7e1
.branch_79e:
    test ebp, ebp
    jne short .branch_7e1
    call FUNCTION_278D4
    test eax, eax
    je short .branch_7eb
    mov dword [STATE_1FB4], 6
    jmp short .branch_7eb
.branch_7b7:
    call FUNCTION_28654
    test eax, eax
    je short .branch_7eb
    mov dword [STATE_1FB4], 7
    jmp short .branch_7eb
.branch_7cc:
    call FUNCTION_29140
    test eax, eax
    je short .branch_7eb
    mov dword [STATE_1FB4], 8
    jmp short .branch_7eb
.branch_7e1:
    mov dword [STATE_1FB4], 1
.branch_7eb:
    mov ebx, dword [STATE_1FB4]
    test ebx, ebx
    je short .branch_810
    mov edx, dword [STATE_EEBFC]
    mov eax, 0x101
    int 0x31
    jb short .branch_806
    sub eax, eax
.branch_806:
    mov eax, 0xffffffff
    jmp near .branch_8ac
.branch_810:
    mov ecx, 1
    mov eax, dword [esp + 4]
    mov dword [STATE_1F70], ebp
    mov dword [STATE_1FB0], ebx
    mov dword [STATE_EEBF8], eax
    mov eax, dword [esp + 8]
    mov dword [STATE_1F6C], ecx
    call FUNCTION_29CE5
    mov eax, dword [esp]
    and eax, strict dword 0xffff
    add eax, strict dword 0x1000
    cmp eax, strict dword 0x10000
    jbe short .branch_85d
    mov eax, dword [esp]
    and eax, strict dword 0xff0000
    add eax, strict dword 0x10000
    mov dword [esp], eax
.branch_85d:
    mov ebx, dword [STATE_1F84]
    xor edx, edx
    shl ebx, 2
    jmp short .branch_882
.branch_86a:
    mov eax, dword [esp]
    mov ecx, dword [esp]
    mov dword [edx + STATE_EC7AC], eax
    add ecx, dword [STATE_1F7C]
    add edx, 4
    mov dword [esp], ecx
.branch_882:
    cmp edx, ebx
    jl short .branch_86a
    call .branch_54e
    mov ebp, 0xff
    mov eax, 0x100
    mov dword [STATE_1F74], ebp
    call .branch_3f5
    call FUNCTION_2F550
    call FUNCTION_29DBF
    xor eax, eax
.branch_8ac:
    add esp, 0xc
    pop ebp
    pop edi
    pop esi
    ret
.branch_8b3:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    cmp dword [STATE_1F6C], 0
    jne short .branch_8d7
    mov esi, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], esi
    jmp near FUNCTION_29AA7
.branch_8d7:
    pushfd
    pop eax
    cli
    mov ebx, dword [STATE_1F6C]
    mov edx, eax
    test ebx, ebx
    jne short .branch_8f2
    mov dword [STATE_1FB4], 2
    jmp short .branch_906
.branch_8f2:
    mov edi, dword [STATE_1F94]
    test edi, edi
    je short .branch_906
    mov eax, dword [edi + 0x74]
    call FUNCTION_29977
    jmp short .branch_8f2
.branch_906:
    xor ebp, ebp
    mov eax, dword [STATE_1F70]
    mov dword [STATE_1F6C], ebp
    cmp eax, 1
    jb short .branch_921
    jbe short .branch_92c
    cmp eax, 6
    je short .branch_933
    jmp short .branch_938
.branch_921:
    test eax, eax
    jne short .branch_938
    call FUNCTION_26D44
    jmp short .branch_938
.branch_92c:
    call FUNCTION_28118
    jmp short .branch_938
.branch_933:
    call FUNCTION_28E60
.branch_938:
    mov eax, dword [STATE_1F70]
    cmp eax, 1
    jb short .branch_94b
    jbe short .branch_956
    cmp eax, 6
    je short .branch_95d
    jmp short .branch_962
.branch_94b:
    test eax, eax
    jne short .branch_962
    call FUNCTION_27A8C
    jmp short .branch_962
.branch_956:
    call FUNCTION_28770
    jmp short .branch_962
.branch_95d:
    call FUNCTION_291F0
.branch_962:
    mov eax, edx
    mov edi, 1
    push eax
    popfd
    mov eax, STATE_1F90
    mov ecx, 0x10
    call FUNCTION_230B4
    mov edx, dword [STATE_EEBFC]
    xor eax, eax
    mov dword [STATE_1F78], edi
    mov dword [STATE_1F90], eax
    mov dword [STATE_1F94], eax
    mov dword [STATE_1F98], eax
    mov dword [STATE_1F9C], eax
    mov dword [STATE_1FA0], eax
    mov eax, 0x101
    int 0x31
    jb short .branch_9ac
    sub eax, eax
.branch_9ac:
    mov eax, STATE_EC7AC
    xor edx, edx
    call FUNCTION_23A61
    jmp near FUNCTION_29AA5
    add byte [eax], al
    add byte [eax], al
    add byte [eax], al
    push ds
    call FUNCTION_25848
    push esi
    mov esi, eax
    lea eax, [edx*8]
    cmp esi, 1
    jne short .branch_a13
    mov esi, dword [eax + STATE_EEC0C]
    test esi, esi
    je near .branch_a7e
    cmp dword [esi + 0x3c], 0
    je near .branch_a7e
    mov eax, esi
    call FUNCTION_2AD48
    cmp dword [esi + 0x3c], 0
    je near .branch_a7e
    mov eax, dword [esi + 0x2c]
    mov dword [ebx], eax
    mov eax, dword [esi + 0x30]
    mov dword [ecx], eax
    mov eax, 1
    pop esi
    pop ds
    ret
.branch_a13:
    test esi, esi
    jne short .branch_a7e
    cmp dword [eax + STATE_EEC10], 0
    je short .branch_a7e
    mov esi, dword [eax + STATE_EEC0C]
    xor ebx, ebx
    mov dword [eax + STATE_EEC10], ebx
    test esi, esi
    je short .branch_a6c
    mov dword [esi + 0x10], ebx
    mov dword [esi + 0x3c], ebx
    push 4
    mov dword [esi + 0x14], 0xffffffff
    mov edx, STATE_EED14
    mov ebx, STATE_EED18
    mov eax, esi
    xor ecx, ecx
    call FUNCTION_2DC08
    push 0
    mov edx, STATE_EED10
    mov ebx, STATE_EED0C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
.branch_a6c:
    cmp dword [STATE_1FC8], 0
    je short .branch_a7e
    mov eax, dword [esi + 0x48]
    call dword [STATE_1FC8]
.branch_a7e:
    xor eax, eax
    pop esi
    pop ds
    ret
.branch_a83:
    push ebx
    push edx
    mov ebx, eax
    pushfd
    pop eax
    cli
    mov edx, dword [STATE_EED14]
    test edx, edx
    je short .branch_a9f
.branch_a94:
    cmp ebx, dword [edx + 0x40]
    je short .branch_a9f
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_a94
.branch_a9f:
    push eax
    popfd
    test edx, edx
    jne short .branch_aaf
    mov dword [STATE_1FCC], 5
.branch_aaf:
    mov eax, edx
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    call .branch_a83
    test eax, eax
    je short .branch_ac3
    mov eax, dword [eax + 0x10]
.branch_ac3:
    ret
    lea eax, [byte eax + 0]
.branch_ac7:
    push ebx
    push edx
    pushfd
    pop eax
    cli
    mov ebx, eax
    xor edx, edx
    xor eax, eax
.branch_ad2:
    cmp dword [eax + STATE_EED2C], 0
    je short .branch_adc
    inc edx
.branch_adc:
    add eax, 0x54
    cmp eax, strict dword 0x2a0
    jne short .branch_ad2
    mov eax, ebx
    push eax
    popfd
    mov eax, edx
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    call .branch_a83
    test eax, eax
    jne short .branch_b0d
    mov ecx, 5
    mov eax, 0xfffffffe
    mov dword [STATE_1FCC], ecx
    pop ecx
    pop ebx
    ret
.branch_b0d:
    cmp dword [eax + 0x10], 0
    je short .branch_b1b
    mov eax, dword [eax + 0x14]
    call FUNCTION_2FD88
.branch_b1b:
    xor ebx, ebx
    xor eax, eax
    mov dword [STATE_1FCC], ebx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    xor edx, edx
.branch_b33:
    cmp dword [edx + STATE_EED2C], 0
    je short .branch_b47
    mov eax, dword [edx + STATE_EED30]
    call FUNCTION_2FD88
.branch_b47:
    add edx, 0x54
    cmp edx, strict dword 0x2a0
    jne short .branch_b33
    xor ecx, ecx
    mov eax, 0x10
    mov dword [STATE_EEC10], ecx
    mov dword [STATE_EEC0C], ecx
    mov dword [STATE_EEC18], ecx
    mov dword [STATE_EEC14], ecx
    xor edx, edx
.branch_b73:
    add eax, 0x28
    mov dword [eax + STATE_EEBE8], edx
    mov dword [eax + STATE_EEBE4], edx
    mov dword [eax + STATE_EEBF0], edx
    mov dword [eax + STATE_EEBEC], edx
    mov dword [eax + STATE_EEBF8], edx
    mov dword [eax + STATE_EEBF4], edx
    mov dword [eax + STATE_EEC00], edx
    mov dword [eax + STATE_EEBFC], edx
    mov dword [eax + STATE_EEC08], edx
    mov dword [eax + STATE_EEC04], edx
    cmp eax, strict dword 0x100
    jne short .branch_b73
    mov esi, STATE_EED1C
    xor eax, eax
    xor edi, edi
    mov dword [STATE_EED0C], eax
    mov dword [STATE_EED10], eax
    mov dword [STATE_EED14], eax
    mov dword [STATE_EED18], eax
.branch_bd6:
    imul eax, edi, 0x54
    xor ebp, ebp
    push ebp
    mov dword [eax + STATE_EED2C], ebp
    mov edx, STATE_EED10
    mov ebx, STATE_EED0C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
    inc edi
    add esi, 0x54
    cmp edi, 8
    jl short .branch_bd6
    xor eax, eax
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push edi
    push ebp
    mov ebx, edx
    call .branch_a83
    mov edx, eax
    test eax, eax
    jne short .branch_c2f
    mov ebp, 5
    mov eax, 0xfffffffe
    mov dword [STATE_1FCC], ebp
    pop ebp
    pop edi
    pop ebx
    ret
.branch_c2f:
    cmp dword [eax + 0x10], 0
    je short .branch_c59
    mov eax, ebx
    call FUNCTION_2F5D0
    mov dword [edx + 0x28], eax
    mov eax, dword [edx + 0x34]
    imul eax, dword [edx + 0x28]
    shr eax, 0x10
    mov dword [edx + 0x38], eax
    mov ebx, dword [edx + 0x38]
    mov eax, dword [edx + 0x14]
    mov edx, ebx
    call FUNCTION_2FD44
.branch_c59:
    xor edi, edi
    xor eax, eax
    mov dword [STATE_1FCC], edi
    pop ebp
    pop edi
    pop ebx
    ret
    push ecx
    push ebp
    sub esp, 8
    mov dword [esp], edx
    call .branch_a83
    mov edx, eax
    mov ecx, eax
    test eax, eax
    jne short .branch_c90
    mov dword [STATE_1FCC], 5
    mov eax, 0xfffffffe
    jmp near .branch_d0a
.branch_c90:
    cmp dword [eax + 0x10], 0
    je short .branch_d00
    and dword [esp], 0x1f
    fild dword [esp]
    fmul qword [STATE_D8C]
    fmul qword [STATE_D94]
    fsin
    fmul qword [STATE_D9C]
    fadd qword [STATE_D9C]
    call FUNCTION_309D0
    fistp dword [esp + 4]
    test ebx, ebx
    jge short .branch_cc6
    xor ebx, ebx
.branch_cc6:
    cmp ebx, strict dword 0xff
    jle short .branch_cd3
    mov ebx, 0xff
.branch_cd3:
    xor edx, edx
    xor eax, eax
    mov dx, word [esp + 4]
    mov ax, word [ecx + 0x14]
    call FUNCTION_2FC24
    mov ax, word [STATE_1FB8]
    shl ebx, 2
    xor edx, edx
    sub eax, ebx
    mov dx, ax
    xor eax, eax
    mov ax, word [ecx + 0x14]
    call FUNCTION_2FBC4
.branch_d00:
    xor ebp, ebp
    xor eax, eax
    mov dword [STATE_1FCC], ebp
.branch_d0a:
    add esp, 8
    pop ebp
    pop ecx
    ret
    lea eax, [byte eax + 0]
    push edx
    test eax, eax
    jge short .branch_d1a
    xor eax, eax
.branch_d1a:
    cmp eax, strict dword 0xff
    jle short .branch_d26
    mov eax, 0xff
.branch_d26:
    mov edx, 0xff
    sub edx, eax
    lea eax, [edx*4]
    mov edx, 0xfff
    sub edx, eax
    mov dword [STATE_1FB8], edx
    pop edx
    ret
    push ebx
    push edx
    mov edx, 0xfff
    mov ebx, dword [STATE_1FB8]
    sub edx, ebx
    mov eax, edx
    sar edx, 0x1f
    shl edx, 2
    db 0x1b, 0xc2 ; sbb eax, edx (load-form encoding)
    sar eax, 2
    mov edx, 0xff
    sub edx, eax
    mov eax, edx
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov esi, dword [STATE_1FBC]
    mov ebx, eax
    call .branch_ac7
    cmp eax, dword [STATE_1FC0]
    jl short .branch_ddf
    pushfd
    pop eax
    cli
    mov edx, dword [STATE_EED14]
    test edx, edx
    je short .branch_d9e
.branch_d93:
    cmp ebx, dword [edx + 0x44]
    jge short .branch_d9e
    mov edx, dword [edx]
    test edx, edx
    jne short .branch_d93
.branch_d9e:
    push eax
    popfd
    test edx, edx
    jne short .branch_db1
    mov esi, dword [STATE_1FBC]
    xor eax, eax
    jmp near .branch_e53
.branch_db1:
    mov eax, dword [edx + 0x40]
    call .branch_a83
    test eax, eax
    jne short .branch_dc9
    mov dword [STATE_1FCC], 5
    jmp short .branch_ddf
.branch_dc9:
    cmp dword [eax + 0x10], 0
    je short .branch_dd7
    mov eax, dword [eax + 0x14]
    call FUNCTION_2FD88
.branch_dd7:
    xor ebp, ebp
    mov dword [STATE_1FCC], ebp
.branch_ddf:
    pushfd
    pop eax
    cli
    mov edi, dword [STATE_EED0C]
    mov ebp, eax
    test edi, edi
    je short .branch_e03
    push 4
    mov edx, STATE_EED0C
    mov ebx, STATE_EED10
    mov eax, edi
    xor ecx, ecx
    call FUNCTION_2DC08
.branch_e03:
    mov eax, ebp
    push eax
    popfd
    test edi, edi
    je short .branch_e4b
    mov ebx, 1
    mov esi, dword [STATE_1FBC]
    xor edx, edx
.branch_e18:
    inc esi
    cmp esi, 1
    jge short .branch_e20
    mov esi, ebx
.branch_e20:
    mov eax, esi
    mov dword [STATE_1FBC], esi
    call .branch_a83
    mov esi, dword [STATE_1FBC]
    test eax, eax
    je short .branch_e3c
    mov eax, dword [eax + 0x10]
    jmp short .branch_e3e
.branch_e3c:
    mov eax, edx
.branch_e3e:
    test eax, eax
    jne short .branch_e18
    mov dword [edi + 0x40], esi
    mov dword [STATE_1FBC], esi
.branch_e4b:
    mov esi, dword [STATE_1FBC]
    mov eax, edi
.branch_e53:
    mov dword [STATE_1FBC], esi
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
