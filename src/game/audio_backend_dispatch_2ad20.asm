bits 32

; Audio/library operation at retail campaign 0x2ad20; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_dispatch_2ad20:
; 10 symbolic dispatch code pointers
    dd CODE_BASE + .branch_9a
    dd CODE_BASE + .branch_a6
    dd CODE_BASE + .branch_dc
    dd CODE_BASE + .branch_e4
    dd CODE_BASE + .branch_e4
    dd CODE_BASE + .branch_e4
    dd CODE_BASE + .branch_eb
    dd CODE_BASE + .branch_101
    dd CODE_BASE + .branch_e4
    dd CODE_BASE + .branch_12d
.branch_28:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 8
    mov ecx, eax
    cmp dword [eax + 0x24], 0
    jbe short .branch_61
    add dword [eax + 0x2c], strict dword 0x8000
    cmp dword [eax + 0x24], strict dword 0x8000
    jae short .branch_4e
    mov eax, dword [eax + 0x24]
    jmp short .branch_53
.branch_4e:
    mov eax, 0x8000
.branch_53:
    mov dword [ecx + 0x30], eax
    mov eax, dword [ecx + 0x30]
    sub dword [ecx + 0x24], eax
    jmp near .branch_1a8
.branch_61:
    mov ebx, dword [eax + 0x18]
    mov dword [eax + 0x3c], 1
    xor edi, edi
.branch_6d:
    add ebx, 4
    xor eax, eax
    mov esi, dword [ebx - 3]
    mov al, byte [ebx - 4]
    and esi, strict dword 0xffffff
    cmp eax, 9
    ja near .branch_159
    shl eax, 2
    mov dword [esp], eax
    mov ebp, dword [esp]
    lea eax, [ebx + esi]
    jmp dword cs:[ebp + CODE_2AD20]
.branch_9a:
    mov dword [ecx + 0x3c], 0
    jmp near .branch_160
.branch_a6:
    xor eax, eax
    mov al, byte [ebx]
    mov edx, 0x10000
    shl eax, 8
    sub edx, eax
    mov eax, 0xf424000
    mov dword [esp], edx
    xor edx, edx
    div dword [esp]
    add ebx, 2
    sub esi, 2
    movzx ebp, byte [ebx - 1]
    mov edx, eax
    test ebp, ebp
    je near .branch_160
.branch_d5:
    add ebx, esi
    jmp near .branch_165
.branch_dc:
    mov edx, dword [ecx + 0x34]
    jmp near .branch_160
.branch_e4:
    mov ebx, eax
    jmp near .branch_165
.branch_eb:
    mov bx, word [ebx]
    and ebx, strict dword 0xffff
    mov dword [ecx + 0x20], ebx
    mov ebx, eax
    mov dword [ecx + 0x1c], eax
    jmp near .branch_165
.branch_101:
    mov ebx, eax
    cmp dword [ecx + 0x20], 0
    jbe short .branch_165
    cmp dword [ecx + 0x1c], 0
    je short .branch_165
    mov ebx, dword [ecx + 0x1c]
    cmp dword [ecx + 0x20], strict dword 0xffff
    jae short .branch_165
    mov eax, dword [ecx + 0x20]
    dec dword [ecx + 0x20]
    mov eax, dword [ecx + 0x20]
    test eax, eax
    jne short .branch_165
    mov dword [ecx + 0x1c], eax
    jmp short .branch_165
.branch_12d:
    mov edx, dword [ebx]
    movzx ebp, byte [ebx + 5]
    xor eax, eax
    mov dword [esp + 4], ebp
    movzx ebp, word [ebx + 6]
    mov al, byte [ebx + 4]
    cmp eax, 8
    jne short .branch_d5
    mov eax, dword [esp + 4]
    cmp eax, 1
    jne short .branch_d5
    test ebp, ebp
    jne short .branch_d5
    mov edi, eax
    add ebx, 0xc
    jmp short .branch_165
.branch_159:
    mov dword [ecx + 0x3c], 0
.branch_160:
    mov edi, 1
.branch_165:
    test edi, edi
    je near .branch_6d
    cmp dword [ecx + 0x3c], 0
    je short .branch_1a8
    lea eax, [ebx + esi]
    mov dword [ecx + 0x18], eax
    mov dword [ecx + 0x2c], ebx
    mov dword [ecx + 0x34], edx
    mov eax, dword [ecx + 0x34]
    imul eax, dword [ecx + 0x28]
    shr eax, 0x10
    mov dword [ecx + 0x38], eax
    cmp esi, strict dword 0x8000
    jae short .branch_198
    mov eax, esi
    jmp short .branch_19d
.branch_198:
    mov eax, 0x8000
.branch_19d:
    mov dword [ecx + 0x30], eax
    mov eax, dword [ecx + 0x30]
    sub esi, eax
    mov dword [ecx + 0x24], esi
.branch_1a8:
    add esp, 8
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push esi
    push edi
    push ebp
    sub esp, 8
    mov edi, eax
    mov ebp, edx
    mov dword [esp + 4], ebx
    mov eax, dword [esp + 0x18]
    call FUNCTION_2AC28
    mov edx, eax
    mov esi, eax
    test eax, eax
    jne short .branch_1e8
    mov ebx, 2
    mov eax, 0xfffffffe
    mov dword [STATE_1FCC], ebx
    jmp near .branch_328
.branch_1e8:
    mov ebx, 5
    mov dword [eax + 0x14], 0xffffffff
    xor eax, eax
    mov ax, word [edi + 0x14]
    add eax, edi
    mov dword [edx + 0x18], eax
    mov dword [edx + 0x1c], 0
    mov dword [edx + 0x20], 0
    mov dword [edx + 0x24], 0
    mov eax, ebp
    call FUNCTION_2F5D0
    mov dword [edx + 0x28], eax
    mov eax, edx
    call .branch_28
    mov eax, dword [esp + 0x1c]
    mov dword [edx + 0x48], eax
    fild dword [esp + 4]
    fmul qword [STATE_DA4]
    fmul qword [STATE_DAC]
    fsin
    fmul qword [STATE_DB4]
    fadd qword [STATE_DB4]
    call FUNCTION_309D0
    fistp dword [esp]
    test ecx, ecx
    jge short .branch_258
    xor ecx, ecx
.branch_258:
    cmp ecx, strict dword 0xff
    jle short .branch_265
    mov ecx, 0xff
.branch_265:
    mov eax, 0xff
    sub eax, ecx
    mov ecx, eax
    pushfd
    pop eax
    cli
    push strict dword CODE_2A880
    mov edi, eax
    xor eax, eax
    push strict dword STATE_F348C
    mov al, bl
    push eax
    xor eax, eax
    mov ax, word [esi + 0x38]
    push eax
    xor eax, eax
    mov ax, word [esp + 0x10]
    push eax
    mov eax, ecx
    mov dx, word [STATE_1FB8]
    shl eax, 2
    sub edx, eax
    mov eax, edx
    and eax, strict dword 0xffff
    mov ecx, dword [esi + 0xc]
    mov ebx, dword [esi + 0x30]
    push eax
    mov edx, dword [esi + 0x2c]
    xor eax, eax
    mov ax, word [esp + 0x30]
    call FUNCTION_307FC
    mov ebp, eax
    cmp eax, -1
    jne short .branch_2ed
    push 0
    mov edx, STATE_EED10
    mov ebx, STATE_EED0C
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
    mov eax, edi
    push eax
    popfd
    mov eax, 7
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_2ed:
    mov dword [esi + 0x14], eax
    push 0
    mov dword [esi + 0x10], 1
    mov edx, STATE_EED18
    mov ebx, STATE_EED14
    mov ecx, 4
    mov eax, esi
    call FUNCTION_2DBE0
    mov dword [ebp*8 + STATE_EEC10], 1
    mov dword [ebp*8 + STATE_EEC0C], esi
    mov eax, edi
    push eax
    popfd
    mov eax, dword [esi + 0x40]
.branch_328:
    add esp, 8
    pop ebp
    pop edi
    pop esi
    ret 8
    lea eax, [byte eax + 0]
.branch_334:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov eax, 0x10
    xor edx, edx
    xor esi, esi
    mov dword [STATE_EEC10], edx
    mov dword [STATE_EEC0C], edx
    mov dword [STATE_EEC18], edx
    mov dword [STATE_EEC14], edx
.branch_35a:
    add eax, 0x28
    mov dword [eax + STATE_EEBE8], esi
    mov dword [eax + STATE_EEBE4], esi
    mov dword [eax + STATE_EEBF0], esi
    mov dword [eax + STATE_EEBEC], esi
    mov dword [eax + STATE_EEBF8], esi
    mov dword [eax + STATE_EEBF4], esi
    mov dword [eax + STATE_EEC00], esi
    mov dword [eax + STATE_EEBFC], esi
    mov dword [eax + STATE_EEC08], esi
    mov dword [eax + STATE_EEC04], esi
    cmp eax, strict dword 0x100
    jne short .branch_35a
    xor edi, edi
    xor esi, esi
    mov dword [STATE_EED0C], edi
    mov dword [STATE_EED10], edi
    mov dword [STATE_EED14], edi
    mov dword [STATE_EED18], edi
.branch_3bc:
    mov dword [esi + STATE_EED24], edi
    mov eax, 0x380
    call FUNCTION_30B10
    mov dword [esi + STATE_EED28], eax
    xor ebx, ebx
    mov dword [esi + STATE_EED2C], ebx
    cmp dword [esi + STATE_EED28], 0
    jne short .branch_3f5
    mov esi, 4
    mov eax, 0xffffffff
    mov dword [STATE_1FCC], esi
    jmp short .branch_41c
.branch_3f5:
    mov eax, STATE_EED1C
    mov edx, STATE_EED10
    mov ecx, 4
    push ebx
    mov ebx, STATE_EED0C
    add eax, esi
    inc edi
    call FUNCTION_2DBE0
    add esi, 0x54
    cmp edi, 8
    jl short .branch_3bc
    xor eax, eax
.branch_41c:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    mov dword [STATE_1FC8], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ecx
    push edx
    push esi
    push edi
    mov edx, dword [STATE_1FC4]
    test edx, edx
    je short .branch_44e
    je short .branch_44e
    call FUNCTION_2A9E8
    xor ecx, ecx
    call FUNCTION_2D8B8
    mov dword [STATE_1FC4], ecx
.branch_44e:
    call FUNCTION_2D7D4
    test eax, eax
    jne short .branch_489
    call .branch_334
    test eax, eax
    je short .branch_46f
    call FUNCTION_2D8B8
    mov eax, 0xffffffff
    pop edi
    pop esi
    pop edx
    pop ecx
    ret
.branch_46f:
    call FUNCTION_2F550
    mov edi, 1
    xor esi, esi
    xor eax, eax
    mov dword [STATE_1FC8], esi
    mov dword [STATE_1FC4], edi
.branch_489:
    pop edi
    pop esi
    pop edx
    pop ecx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    cmp dword [STATE_1FC4], 0
    je short .branch_4ac
    call FUNCTION_2A9E8
    xor ebx, ebx
    call FUNCTION_2D8B8
    mov dword [STATE_1FC4], ebx
.branch_4ac:
    pop ebx
    ret
