bits 32

; Runtime floating conversion helpers; preserve scanning, scaling, and x87 stack contracts.
runtime_float_3af65:
.branch_0:
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 4
    mov edi, eax
    mov esi, edx
    cmp edx, ebx
    je short .branch_60
    mov dword [ebp - 4], edi
    mov ch, byte [eax + 1]
    lea edx, [ebx + eax]
    add eax, esi
.branch_1c:
    dec esi
    dec eax
    dec edx
    mov cl, byte [eax]
    dec ebx
    mov byte [edx], cl
    cmp eax, dword [ebp - 4]
    jne short .branch_1c
    cmp byte [edi], 0x2e
    jne short .branch_37
    dec ebx
    lea eax, [edi + ebx]
    mov byte [eax], 0x30
    jmp short .branch_54
.branch_37:
    cmp byte [edi], 0x2b
    je short .branch_41
    cmp byte [edi], 0x2d
    jne short .branch_54
.branch_41:
    cmp ch, 0x2e
    jne short .branch_54
    lea eax, [edi + ebx]
    dec ebx
    mov byte [eax], 0x30
    lea eax, [edi + ebx]
    mov dl, byte [edi]
    mov byte [eax], dl
.branch_54:
    mov edx, 0x20
    mov eax, edi
    call FUNCTION_236C3
.branch_60:
    leave
    pop edi
    pop esi
    pop ecx
    ret
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x34
    mov edi, dword [ebp + 0x10]
    mov dword [ebp - 0x10], eax
    mov ch, cl
    lea eax, [ebp - 0x34]
    push eax
    push dword [edx + 4]
    push dword [edx]
    call FUNCTION_3B3DB
    test eax, eax
    je short .branch_a6
    mov eax, dword [ebp - 0x10]
    xor esi, esi
    jmp short .branch_9a
.branch_8e:
    cmp esi, edi
    jge short .branch_98
    mov dl, byte [ebp + esi - 0x34]
    mov byte [eax], dl
.branch_98:
    inc eax
    inc esi
.branch_9a:
    cmp byte [ebp + esi - 0x34], 0
    jne short .branch_8e
    jmp near .branch_233
.branch_a6:
    mov cl, byte [ebp + 0x20]
    cmp cl, 0x47
    jne short .branch_106
    fld qword [edx]
    fabs
    fstp qword [ebp - 0x20]
    fldz
    fcomp qword [ebp - 0x20]
    fnstsw ax
    sahf
    je short .branch_fd
    fld qword [ebp - 0x20]
    fldlg2
    fxch st1
    fyl2x
    fst qword [ebp - 0x20]
    call FUNCTION_309D0
    fistp dword [ebp - 4]
    cmp dword [ebp - 4], -4
    jl short .branch_de
    cmp ebx, dword [ebp - 4]
    jg short .branch_e2
.branch_de:
    mov cl, 0x45
    jmp short .branch_106
.branch_e2:
    fldz
    fcomp qword [ebp - 0x20]
    fnstsw ax
    sahf
    ja short .branch_ef
    inc dword [ebp - 4]
.branch_ef:
    mov dword [ebp + 0x14], 0
    mov cl, 0x46
    sub ebx, dword [ebp - 4]
    jmp short .branch_106
.branch_fd:
    mov dword [ebp + 0x14], 0
    mov cl, 0x46
.branch_106:
    cmp cl, 0x45
    jne short .branch_130
    mov eax, ebx
    neg eax
    cmp eax, dword [ebp + 0x14]
    jge short .branch_11c
    lea eax, [ebx + 2]
    cmp eax, dword [ebp + 0x14]
    jg short .branch_130
.branch_11c:
    mov eax, dword [ebp - 0x10]
    mov edx, 0x2a
    mov ebx, edi
    call FUNCTION_236C3
    jmp near .branch_247
.branch_130:
    mov esi, ebx
    cmp byte [ebp + 0x20], 0x45
    jne short .branch_14a
    cmp dword [ebp + 0x14], 0
    jle short .branch_143
    lea esi, [ebx + 1]
    jmp short .branch_14a
.branch_143:
    jge short .branch_14a
    mov esi, dword [ebp + 0x14]
    add esi, ebx
.branch_14a:
    mov eax, dword [edx]
    mov dword [ebp - 0x18], eax
    mov eax, dword [edx + 4]
    mov dword [ebp - 0x14], eax
    fldz
    fcomp qword [ebp - 0x18]
    fnstsw ax
    sahf
    je short .branch_17b
    cmp cl, 0x45
    je short .branch_17b
    cmp dword [ebp + 0x14], 0
    je short .branch_17b
    push dword [ebp + 0x14]
    push dword [ebp - 0x14]
    push dword [ebp - 0x18]
    call FUNCTION_3B48A
    fstp qword [ebp - 0x18]
.branch_17b:
    lea eax, [ebp - 0x34]
    push eax
    movzx eax, cl
    push eax
    lea eax, [ebp - 0xc]
    push eax
    lea eax, [ebp - 8]
    push eax
    push esi
    push dword [ebp - 0x14]
    push dword [ebp - 0x18]
    mov edx, dword [ebp - 0x10]
    call FUNCTION_3B55D
    lea eax, [edx + 1]
    cmp dword [ebp - 0xc], 0
    je short .branch_1a8
    mov byte [edx], 0x2d
    jmp short .branch_1af
.branch_1a8:
    test ch, ch
    je short .branch_1b1
    mov byte [edx], 0x2b
.branch_1af:
    mov edx, eax
.branch_1b1:
    cmp cl, 0x45
    jne short .branch_209
    mov ebx, dword [ebp + 0x14]
    mov ecx, esi
    mov eax, edx
    lea edx, [ebp - 0x34]
    sub ecx, dword [ebp + 0x14]
    call FUNCTION_3AEFE
    mov ebx, eax
    mov esi, eax
    mov edx, eax
    sub esi, dword [ebp - 0x10]
    cmp byte [ebp + 0x1c], 0
    je short .branch_1e4
    cmp esi, edi
    jge short .branch_1e4
    mov al, byte [ebp + 0x1c]
    inc esi
    lea edx, [ebx + 1]
    mov byte [ebx], al
.branch_1e4:
    fldz
    fcomp qword [ebp - 0x18]
    fnstsw ax
    sahf
    je short .branch_1f4
    mov eax, dword [ebp + 0x14]
    sub dword [ebp - 8], eax
.branch_1f4:
    mov ebx, dword [ebp + 0x18]
    mov ecx, edi
    mov eax, edx
    mov edx, dword [ebp - 8]
    sub ecx, esi
    call FUNCTION_3AE5C
    add esi, eax
    jmp short .branch_233
.branch_209:
    mov ebx, dword [ebp - 8]
    mov eax, edx
    inc ebx
    sub eax, dword [ebp - 0x10]
    add ebx, esi
    add eax, ebx
    cmp edi, eax
    jge short .branch_21f
    lea esi, [edi + 1]
    jmp short .branch_233
.branch_21f:
    mov ebx, dword [ebp - 8]
    mov ecx, esi
    mov eax, edx
    lea edx, [ebp - 0x34]
    call FUNCTION_3AEFE
    mov esi, eax
    sub esi, dword [ebp - 0x10]
.branch_233:
    cmp esi, edi
    jg near .branch_11c
    mov eax, dword [ebp - 0x10]
    mov edx, esi
    mov ebx, edi
    call .branch_0
.branch_247:
    leave
    pop edi
    pop esi
    ret 0x14
    push ebx
    push ecx
    push esi
    push edi
    push ebp
    mov ebp, esp
    sub esp, 0x28
    push edx
    mov dword [ebp - 0xc], eax
.branch_25b:
    mov dl, byte [eax]
    cmp dl, 0x20
    je short .branch_26c
    cmp dl, 9
    jb short .branch_26f
    cmp dl, 0xd
    ja short .branch_26f
.branch_26c:
    inc eax
    jmp short .branch_25b
.branch_26f:
    lea ebx, [eax + 1]
    xor cl, cl
    cmp dl, 0x2b
    je short .branch_280
    cmp dl, 0x2d
    jne short .branch_282
    mov cl, 1
.branch_280:
    mov eax, ebx
.branch_282:
    mov bl, 0x30
    xor edx, edx
    xor esi, esi
.branch_288:
    mov bh, byte [eax]
    mov byte [ebp - 4], bh
    inc eax
    cmp bh, 0x2e
    jne short .branch_29d
    test cl, 8
    jne short .branch_2c7
    or cl, 8
    jmp short .branch_288
.branch_29d:
    cmp bh, 0x30
    jb short .branch_2c7
    cmp bh, 0x39
    ja short .branch_2c7
    test cl, 8
    je short .branch_2ad
    inc esi
.branch_2ad:
    or bl, byte [ebp - 4]
    cmp bl, 0x30
    je short .branch_2c2
    cmp edx, 0x11
    jge short .branch_2c1
    mov bh, byte [ebp - 4]
    mov byte [ebp + edx - 0x28], bh
.branch_2c1:
    inc edx
.branch_2c2:
    or cl, 4
    jmp short .branch_288
.branch_2c7:
    xor ebx, ebx
    test cl, 4
    je near .branch_341
    cmp byte [ebp - 4], 0x65
    je short .branch_2ea
    cmp byte [ebp - 4], 0x45
    je short .branch_2ea
    cmp byte [ebp - 4], 0x64
    je short .branch_2ea
    cmp byte [ebp - 4], 0x44
    jne short .branch_33d
.branch_2ea:
    lea edi, [eax - 1]
    mov dword [ebp - 8], edi
    lea edi, [eax + 1]
    mov ch, byte [eax]
    cmp ch, 0x2b
    je short .branch_302
    cmp ch, 0x2d
    jne short .branch_304
    or cl, 2
.branch_302:
    mov eax, edi
.branch_304:
    and cl, 0xfb
.branch_307:
    mov ch, byte [eax]
    cmp ch, 0x30
    jb short .branch_32c
    cmp ch, 0x39
    ja short .branch_32c
    cmp ebx, strict dword 0x3e8
    jge short .branch_326
    imul ebx, ebx, 0xa
    movzx edi, ch
    add ebx, edi
    sub ebx, 0x30
.branch_326:
    or cl, 4
    inc eax
    jmp short .branch_307
.branch_32c:
    test cl, 2
    je short .branch_333
    neg ebx
.branch_333:
    test cl, 4
    jne short .branch_33e
    mov eax, dword [ebp - 8]
    jmp short .branch_33e
.branch_33d:
    dec eax
.branch_33e:
    mov dword [ebp - 0xc], eax
.branch_341:
    sub ebx, esi
    cmp edx, 0x11
    jle short .branch_352
    sub edx, 0x11
    add ebx, edx
    mov edx, 0x11
.branch_352:
    test edx, edx
    jle short .branch_361
    cmp byte [ebp + edx - 0x29], 0x30
    jne short .branch_361
    dec edx
    inc ebx
    jmp short .branch_352
.branch_361:
    test edx, edx
    jne short .branch_370
    mov dword [ebp - 0x14], edx
    mov dword [ebp - 0x10], edx
    jmp near .branch_3e0
.branch_370:
    mov byte [ebp + edx - 0x28], 0
    lea eax, [ebp - 0x28]
    lea edx, [ebp - 0x14]
    call FUNCTION_3B778
    cmp ebx, strict dword 0x134
    jle short .branch_3ac
    call FUNCTION_3B81D
    test cl, 1
    je short .branch_39a
    fld qword [STATE_15AC]
    jmp short .branch_3db
.branch_39a:
    mov eax, dword [STATE_15AC]
    mov dword [ebp - 0x14], eax
    mov eax, dword [STATE_15B0]
.branch_3a7:
    mov dword [ebp - 0x10], eax
    jmp short .branch_3e0
.branch_3ac:
    cmp ebx, strict dword 0xfffffebb
    jge short .branch_3c0
    call FUNCTION_3B81D
    xor eax, eax
    mov dword [ebp - 0x14], eax
    jmp short .branch_3a7
.branch_3c0:
    test ebx, ebx
    je short .branch_3d3
    push ebx
    push dword [ebp - 0x10]
    push dword [ebp - 0x14]
    call FUNCTION_3B48A
    fstp qword [ebp - 0x14]
.branch_3d3:
    test cl, 1
    je short .branch_3e0
    fld qword [ebp - 0x14]
.branch_3db:
    fchs
    fstp qword [ebp - 0x14]
.branch_3e0:
    cmp dword [ebp - 0x2c], 0
    je short .branch_3ee
    mov edx, dword [ebp - 0x2c]
    mov eax, dword [ebp - 0xc]
    mov dword [edx], eax
.branch_3ee:
    fld qword [ebp - 0x14]
    leave
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
    mov dword [STATE_37D8], eax
    ret
