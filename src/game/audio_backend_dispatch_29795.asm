bits 32

; Audio/library operation at retail campaign 0x29795; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_dispatch_29795:
; 4 symbolic dispatch code pointers
    dd CODE_BASE + .branch_59
    dd CODE_BASE + .branch_64
    dd CODE_BASE + .branch_6f
    dd CODE_BASE + .branch_7a
.branch_10:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov esi, eax
    mov ecx, dword [STATE_1F7C]
    mov edx, esi
    mov eax, dword [STATE_1F8C]
    shl edx, 2
    sar ecx, 2
    mov edi, dword [edx + STATE_EC7AC]
    cld
    push es
    push ds
    pop es
    rep stosd
    pop es
    mov ebx, dword [STATE_1F94]
    mov ecx, edx
.branch_3f:
    test ebx, ebx
    je near .branch_313
    mov eax, dword [STATE_1F88]
    cmp eax, 3
    ja short .branch_83
    jmp dword cs:[eax*4 + CODE_29795]
.branch_59:
    mov eax, ebx
    mov edx, esi
    call FUNCTION_292AC
    jmp short .branch_83
.branch_64:
    mov eax, ebx
    mov edx, esi
    call FUNCTION_29343
    jmp short .branch_83
.branch_6f:
    mov eax, ebx
    mov edx, esi
    call FUNCTION_2942B
    jmp short .branch_83
.branch_7a:
    mov eax, ebx
    mov edx, esi
    call FUNCTION_29588
.branch_83:
    cmp dword [ebx + 0x30], 0
    setne dl
    and edx, strict dword 0xff
    mov dword [ecx + ebx + 0x34], edx
    mov ebx, dword [ebx]
    jmp short .branch_3f
.branch_98:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    mov ebp, eax
    pushfd
    pop eax
    cli
    mov esi, dword [STATE_1F94]
    mov dword [esp], eax
    shl ebp, 2
.branch_b2:
    test esi, esi
    je short .branch_106
    mov edx, dword [esi + ebp + 0x34]
    mov edi, dword [esi]
    test edx, edx
    jne short .branch_102
    push 4
    mov edx, STATE_1F94
    mov ebx, STATE_1F98
    mov eax, esi
    xor ecx, ecx
    call FUNCTION_2DC08
    push 0
    mov edx, STATE_1FA0
    mov ebx, STATE_1F9C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
    cmp dword [STATE_1FB0], 0
    je short .branch_102
    mov eax, dword [esi + 0x88]
    call dword [STATE_1FB0]
.branch_102:
    mov esi, edi
    jmp short .branch_b2
.branch_106:
    mov eax, dword [esp]
    push eax
    popfd
    add esp, 4
    jmp near .branch_312
    push ebx
    push ecx
    push edx
    mov eax, dword [STATE_1FA8]
    call .branch_98
    mov eax, dword [STATE_1FA4]
    mov ebx, dword [STATE_1F84]
    lea edx, [eax + 1]
    mov dword [STATE_1FA8], eax
    mov dword [STATE_1FA4], edx
    cmp edx, ebx
    jl short .branch_145
    xor ecx, ecx
    mov dword [STATE_1FA4], ecx
.branch_145:
    mov eax, dword [STATE_1FA4]
    call .branch_10
    pop edx
    pop ecx
    pop ebx
    ret
.branch_153:
    push ebx
    push edx
    mov ebx, eax
    pushfd
    pop eax
    cli
    mov edx, dword [STATE_1F94]
.branch_160:
    test edx, edx
    je short .branch_16d
    cmp ebx, dword [edx + 0x74]
    je short .branch_16d
    mov edx, dword [edx]
    jmp short .branch_160
.branch_16d:
    push eax
    popfd
    test edx, edx
    jne short .branch_17d
    mov dword [STATE_1FB4], 5
.branch_17d:
    mov eax, edx
    pop edx
    pop ebx
    ret
    push ebx
    cmp dword [STATE_1F6C], 0
    jne short .branch_19b
    mov ebx, 2
    xor eax, eax
    mov dword [STATE_1FB4], ebx
    pop ebx
    ret
.branch_19b:
    call .branch_153
    test eax, eax
    je short .branch_1a9
    mov eax, 1
.branch_1a9:
    pop ebx
    ret
    push ebx
    push ecx
    cmp dword [STATE_1F6C], 0
    jne short .branch_1c9
    mov ebx, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ebx
    pop ecx
    pop ebx
    ret
.branch_1c9:
    mov ecx, dword [STATE_1F94]
    test ecx, ecx
    je short .branch_1dd
    mov eax, dword [ecx + 0x74]
    call .branch_1e2
    jmp short .branch_1c9
.branch_1dd:
    xor eax, eax
    pop ecx
    pop ebx
    ret
.branch_1e2:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov esi, eax
    cmp dword [STATE_1F6C], 0
    jne short .branch_208
    mov edi, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], edi
    jmp near .branch_312
.branch_208:
    pushfd
    pop eax
    cli
    mov edi, eax
    mov eax, esi
    call .branch_153
    mov esi, eax
    test eax, eax
    jne short .branch_233
    mov eax, edi
    mov esi, 5
    push eax
    popfd
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], esi
    jmp near .branch_312
.branch_233:
    push 4
    mov edx, STATE_1F94
    mov ebx, STATE_1F98
    xor ecx, ecx
    mov ebp, dword [eax + 0x88]
    call FUNCTION_2DC08
    push 0
    mov edx, STATE_1FA0
    mov ebx, STATE_1F9C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
    mov eax, edi
    push eax
    popfd
    cmp dword [STATE_1FB0], 0
    je short .branch_279
    mov eax, ebp
    call dword [STATE_1FB0]
.branch_279:
    xor ecx, ecx
    xor eax, eax
    mov dword [STATE_1FB4], ecx
    jmp near .branch_312
    push ebx
    push ecx
    push edx
    mov ebx, dword [STATE_1F6C]
    xor edx, edx
    test ebx, ebx
    jne short .branch_2a8
    mov ecx, 2
    xor eax, eax
    mov dword [STATE_1FB4], ecx
    pop edx
    pop ecx
    pop ebx
    ret
.branch_2a8:
    pushfd
    pop eax
    cli
    mov ebx, eax
    mov eax, dword [STATE_1F94]
.branch_2b2:
    test eax, eax
    je short .branch_2bb
    inc edx
    mov eax, dword [eax]
    jmp short .branch_2b2
.branch_2bb:
    mov eax, ebx
    push eax
    popfd
    mov eax, edx
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov edi, eax
    pushfd
    pop eax
    cli
    mov edx, dword [STATE_1F9C]
    mov esi, eax
    test edx, edx
    jne short .branch_302
    mov eax, dword [STATE_1F94]
    mov edx, eax
.branch_2e3:
    test eax, eax
    je short .branch_2f5
    mov ebx, dword [eax + 0x78]
    cmp ebx, dword [edx + 0x78]
    jge short .branch_2f1
    mov edx, eax
.branch_2f1:
    mov eax, dword [eax]
    jmp short .branch_2e3
.branch_2f5:
    cmp edi, dword [edx + 0x78]
    jl short .branch_302
    mov eax, dword [edx + 0x74]
    call .branch_1e2
.branch_302:
    mov edi, dword [STATE_1F9C]
    test edi, edi
    jne short .branch_319
    mov eax, esi
    push eax
    popfd
    xor eax, eax
.branch_312:
    pop ebp
.branch_313:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_319:
    push 4
    mov edx, STATE_1F9C
    mov ebx, STATE_1FA0
    mov eax, edi
    xor ecx, ecx
    call FUNCTION_2DC08
    mov ecx, 2
    mov eax, esi
    mov edx, 1
    push eax
    popfd
.branch_33c:
    mov ebp, dword [STATE_1FAC]
    inc ebp
    mov dword [STATE_1FAC], ebp
    cmp ebp, 1
    jge short .branch_354
    mov dword [STATE_1FAC], edx
.branch_354:
    mov ebx, dword [STATE_1F6C]
    mov eax, dword [STATE_1FAC]
    test ebx, ebx
    jne short .branch_36d
    mov dword [STATE_1FB4], ecx
    xor eax, eax
    jmp short .branch_37b
.branch_36d:
    call .branch_153
    test eax, eax
    je short .branch_37b
    mov eax, 1
.branch_37b:
    test eax, eax
    jne short .branch_33c
    mov eax, dword [STATE_1FAC]
    mov dword [edi + 0x74], eax
    mov eax, edi
    jmp short .branch_312
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    cmp dword [STATE_1F6C], 0
    jne short .branch_3ae
    mov ebp, 2
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], ebp
    jmp near FUNCTION_2933D
.branch_3ae:
    call .branch_153
    mov ebx, eax
    test eax, eax
    jne short .branch_3ce
    mov edi, 5
    mov eax, 0xffffffff
    mov dword [STATE_1FB4], edi
    jmp near FUNCTION_2933D
.branch_3ce:
    mov eax, edx
    call FUNCTION_2F5D0
    mov dword [ebx + 0x18], eax
    mov eax, dword [ebx + 0x24]
    imul eax, dword [ebx + 0x18]
    xor edx, edx
    mov ecx, dword [STATE_EEBF4]
    div ecx
    xor esi, esi
    mov dword [STATE_1FB4], esi
    mov dword [ebx + 0x28], eax
    xor eax, eax
    jmp near FUNCTION_2933D
.branch_3fb:
    push esi
    push edi
    push ebp
    cmp dword [STATE_1F6C], 0
    jne short .branch_41a
    mov dword [STATE_1FB4], 2
    mov eax, 0xffffffff
    pop ebp
    pop edi
    pop esi
    ret
.branch_41a:
    call .branch_153
    test eax, eax
    jne short .branch_437
    mov ebp, 5
    mov eax, 0xfffffffe
    mov dword [STATE_1FB4], ebp
    pop ebp
    pop edi
    pop esi
    ret
.branch_437:
    cmp edx, strict dword 0xff
    jge short .branch_443
    mov esi, edx
    jmp short .branch_448
.branch_443:
    mov esi, 0xff
.branch_448:
    test esi, esi
    jge short .branch_450
    xor edx, edx
    jmp short .branch_45d
.branch_450:
    cmp edx, strict dword 0xff
    jl short .branch_45d
    mov edx, 0xff
.branch_45d:
    sar edx, 4
    mov dword [eax + 0x7c], edx
    cmp ebx, strict dword 0xff
    jge short .branch_46f
    mov edx, ebx
    jmp short .branch_474
.branch_46f:
    mov edx, 0xff
.branch_474:
    test edx, edx
    jge short .branch_47c
    xor ebx, ebx
    jmp short .branch_489
.branch_47c:
    cmp ebx, strict dword 0xff
    jl short .branch_489
    mov ebx, 0xff
.branch_489:
    sar ebx, 4
    mov dword [eax + 0x80], ebx
    cmp ecx, strict dword 0xff
    jge short .branch_49e
    mov edx, ecx
    jmp short .branch_4a3
.branch_49e:
    mov edx, 0xff
.branch_4a3:
    test edx, edx
    jge short .branch_4ab
    xor edx, edx
    jmp short .branch_4bc
.branch_4ab:
    cmp ecx, strict dword 0xff
    jge short .branch_4b7
    mov edx, ecx
    jmp short .branch_4bc
.branch_4b7:
    mov edx, 0xff
.branch_4bc:
    xor edi, edi
    sar edx, 4
    mov dword [STATE_1FB4], edi
    mov dword [eax + 0x84], edx
    xor eax, eax
    pop ebp
    pop edi
    pop esi
    ret
    push ecx
    push esi
    test ebx, ebx
    jge short .branch_4de
    neg ebx
    add edx, 0x10
.branch_4de:
    cmp ebx, strict dword 0xff
    jge short .branch_4ea
    mov ecx, ebx
    jmp short .branch_4ef
.branch_4ea:
    mov ecx, 0xff
.branch_4ef:
    test ecx, ecx
    jge short .branch_4f7
    xor ecx, ecx
    jmp short .branch_508
.branch_4f7:
    cmp ebx, strict dword 0xff
    jge short .branch_503
    mov ecx, ebx
    jmp short .branch_508
.branch_503:
    mov ecx, 0xff
.branch_508:
    mov esi, edx
    sar ecx, 4
    and esi, 0x1f
    mov edx, ecx
    shl esi, 5
    xor ecx, ecx
    mov cl, byte [nosplit esi + edx*2 + STATE_EC7EC]
    movzx esi, byte [nosplit esi + edx*2 + STATE_EC7ED]
    mov edx, 0xff
    sub edx, ebx
    test edx, edx
    jge short .branch_533
    xor edx, edx
.branch_533:
    mov ebx, ecx
    mov ecx, esi
    call .branch_3fb
    pop esi
    pop ecx
    ret
    nop
