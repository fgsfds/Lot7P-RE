bits 32

; Audio/library operation at retail campaign 0x26954; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_26954:
.branch_0:
    push ebx
    push edx
    mov eax, dword [STATE_1EA0]
    mov edx, 0x21
    lea ebx, [eax*4]
    sub eax, eax
    in al, dx
    and eax, dword [ebx + AUDIO_IRQ_MASKS]
    mov edx, 0x21
    out dx, al
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_28:
    push ebx
    push edx
    mov eax, dword [STATE_1EA0]
    mov ebx, dword [eax*4 + AUDIO_IRQ_MASKS]
    mov edx, 0x21
    not ebx
    sub eax, eax
    in al, dx
    or eax, ebx
    out dx, al
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call FUNCTION_25848
    cmp dword [STATE_EC738], strict dword 0x400
    jl short .branch_a1
    mov edx, dword [STATE_1E98]
    mov al, 0x82
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1E98]
    add edx, 5
    sub eax, eax
    in al, dx
    test al, 2
    je short .branch_8a
    mov edx, dword [STATE_1E98]
    add edx, 0xf
    jmp short .branch_aa
.branch_8a:
    test al, 1
    jne short .branch_a1
    mov dx, word [STATE_EC74E]
    mov eax, dword [STATE_EC74A]
    call FUNCTION_25850
    jmp short .branch_ad
.branch_a1:
    mov edx, dword [STATE_1E98]
    add edx, 0xe
.branch_aa:
    sub eax, eax
    in al, dx
.branch_ad:
    mov eax, dword [STATE_1EB4]
    mov ebx, dword [STATE_EC73C]
    add ebx, eax
    mov ecx, dword [STATE_EC744]
    mov dword [STATE_EC73C], ebx
    cmp ebx, ecx
    jb short .branch_d4
    mov eax, dword [STATE_EC740]
    mov dword [STATE_EC73C], eax
.branch_d4:
    cmp dword [STATE_EC738], strict dword 0x200
    jge short .branch_ea
    mov eax, dword [STATE_1EB4]
    call .branch_524
.branch_ea:
    cmp dword [STATE_EC72C], 0
    je short .branch_f9
    call dword [STATE_EC72C]
.branch_f9:
    mov edx, 0x20
    mov al, 0x20
    out dx, al
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
.branch_109:
    dec ebx
    test ebx, ebx
    ja near .branch_211
    mov dword [STATE_1EE0], esi
    mov eax, esi
    add esp, 4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_124:
    push ebx
    push ecx
    push edx
    push esi
    mov esi, 0xffffffff
    mov ecx, dword [STATE_1E98]
    mov ebx, 0xffff
    add ecx, 0xe
.branch_13b:
    mov edx, ecx
    sub eax, eax
    in al, dx
    test al, 0x80
    je short .branch_154
    mov edx, dword [STATE_1E98]
    add edx, 0xa
    sub eax, eax
    in al, dx
    mov esi, eax
    jmp short .branch_159
.branch_154:
    dec ebx
    test ebx, ebx
    ja short .branch_13b
.branch_159:
    cmp esi, -1
    jne short .branch_168
    mov dword [STATE_1EE0], 7
.branch_168:
    mov eax, esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
.branch_170:
    push ebx
    push edx
    mov edx, dword [STATE_1E98]
    mov al, 1
    add edx, 6
    out dx, al
    sub al, al
.branch_180:
    dec al
    jne short .branch_180
    xor al, al
    mov ebx, 7
    out dx, al
    mov edx, 0x64
.branch_191:
    call .branch_124
    cmp eax, strict dword 0xaa
    jne short .branch_1a1
    xor ebx, ebx
    jmp short .branch_1a6
.branch_1a1:
    dec edx
    test edx, edx
    jg short .branch_191
.branch_1a6:
    mov dword [STATE_1EE0], ebx
    mov eax, ebx
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push edx
    mov eax, 0xe1
    call .branch_1f4
    call .branch_124
    mov edx, eax
    call .branch_124
    cmp edx, -1
    je short .branch_1d5
    cmp eax, -1
    jne short .branch_1dc
.branch_1d5:
    mov eax, 0xffffffff
    pop edx
    ret
.branch_1dc:
    shl edx, 8
    add eax, edx
    pop edx
    ret
    nop
    mov eax, 0xd1
    jmp short .branch_1f4
    nop
.branch_1ec:
    mov eax, 0xd3
    lea eax, [byte eax + 0]
.branch_1f4:
    push ebx
    push ecx
    push edx
    push esi
    sub esp, 4
    mov dword [esp], eax
    mov esi, 7
    mov ecx, dword [STATE_1E98]
    mov ebx, 0xffff
    add ecx, 0xc
.branch_211:
    mov edx, ecx
    sub eax, eax
    in al, dx
    test al, 0x80
    jne near .branch_109
    mov al, byte [esp]
    out dx, al
    xor esi, esi
    mov dword [STATE_1EE0], esi
    mov eax, esi
    add esp, 4
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_234:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov ebx, dword [STATE_1E9C]
    lea edx, [ebx*4]
    add edx, ebx
    mov ebx, AUDIO_BACKEND_CAPABILITIES
    shl edx, 2
    add ebx, edx
    cmp dword [STATE_EC738], strict dword 0x400
    jge near .branch_2f6
    mov ecx, dword [STATE_1EBC]
    imul ecx, eax
    mov edi, dword [ebx + 0xc]
    cmp ecx, edi
    jge short .branch_282
    mov ebp, dword [STATE_1EBC]
    mov edx, edi
    mov eax, edi
    sar edx, 0x1f
    idiv ebp
.branch_282:
    mov edx, dword [ebx + 0x10]
    cmp ecx, edx
    jle short .branch_296
    mov ebx, dword [STATE_1EBC]
    mov eax, edx
    sar edx, 0x1f
    idiv ebx
.branch_296:
    mov ebx, dword [STATE_1EBC]
    imul ebx, eax
    xor edx, edx
    mov eax, 0xf424000
    div ebx
    mov ebx, 0x10000
    sub ebx, eax
    shr ebx, 8
    mov eax, ebx
    mov ecx, 0x10000
    shl eax, 8
    sub ecx, eax
    mov eax, 0xf424000
    mov edx, eax
    sar edx, 0x1f
    idiv ecx
    mov ecx, dword [STATE_1EBC]
    xor edx, edx
    mov dword [STATE_1EC0], eax
    div ecx
    mov dword [STATE_1EC0], eax
    mov eax, 0x40
    call .branch_1f4
    mov eax, ebx
    call .branch_1f4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_2f6:
    mov ecx, dword [ebx + 0xc]
    mov dword [STATE_1EC0], eax
    cmp eax, ecx
    jae short .branch_308
    mov dword [STATE_1EC0], ecx
.branch_308:
    mov eax, dword [STATE_1EC0]
    mov esi, dword [ebx + 0x10]
    cmp eax, esi
    jbe short .branch_31a
    mov dword [STATE_1EC0], esi
.branch_31a:
    mov eax, 0x41
    xor edx, edx
    xor ebx, ebx
    mov dl, byte [STATE_1EC1]
    mov bl, byte [STATE_1EC0]
    call .branch_1f4
    mov eax, edx
    call .branch_1f4
    mov eax, ebx
    call .branch_1f4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    mov eax, dword [STATE_1EC0]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_354:
    push ebx
    push ecx
    push edx
    sub esp, 4
    mov ebx, eax
    mov ecx, dword [STATE_1E9C]
    lea eax, [ecx*4]
    add eax, ecx
    mov dl, byte [eax*4 + AUDIO_FORMAT_CAPABILITIES]
    and ebx, 3
    test dl, 1
    jne short .branch_37d
    and bl, 0xfe
.branch_37d:
    lea eax, [ecx*4]
    add eax, ecx
    test byte [eax*4 + AUDIO_FORMAT_CAPABILITIES], 2
    jne short .branch_393
    and bl, 0xfd
.branch_393:
    mov eax, dword [ebx*4 + BYTES_PER_AUDIO_FRAME]
    mov dword [STATE_1EB8], ebx
    mov dword [STATE_1EBC], eax
    cmp ecx, 2
    je short .branch_3af
    cmp ecx, 4
    jne short .branch_3e7
.branch_3af:
    mov edx, dword [STATE_1E98]
    mov al, 0xe
    add edx, 4
    out dx, al
    mov ecx, dword [STATE_1E98]
    add ecx, 5
    mov edx, ecx
    sub eax, eax
    in al, dx
    test bl, 1
    je short .branch_3d2
    or al, 2
    jmp short .branch_3d4
.branch_3d2:
    and al, 0xfd
.branch_3d4:
    mov dword [esp], eax
    mov al, byte [esp]
    mov edx, ecx
    out dx, al
    mov eax, dword [STATE_1EC0]
    call .branch_234
.branch_3e7:
    mov eax, ebx
    add esp, 4
    pop edx
    pop ecx
    pop ebx
    ret
.branch_3f0:
    push ebx
    push edx
    mov eax, dword [STATE_1EA0]
    mov ebx, dword [eax*4 + AUDIO_IRQ_MASKS]
    mov edx, 0x21
    not ebx
    sub eax, eax
    in al, dx
    or eax, ebx
    out dx, al
    mov edx, dword [STATE_1EC4]
    cmp edx, strict dword 0xffff
    jne short .branch_420
    call .branch_170
    jmp short .branch_427
.branch_420:
    mov eax, edx
    call .branch_1f4
.branch_427:
    mov eax, 0xd3
    xor ebx, ebx
    call .branch_1f4
    mov dword [STATE_EC734], ebx
    mov dword [STATE_EC740], ebx
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_444:
    push ebx
    push ecx
    push esi
    mov ecx, eax
    mov esi, edx
    test byte [STATE_1EB8], 2
    je short .branch_45b
    mov eax, dword [STATE_1EA8]
    jmp short .branch_460
.branch_45b:
    mov eax, dword [STATE_1EA4]
.branch_460:
    cmp eax, -1
    jne short .branch_473
    mov dword [STATE_1EE0], 4
    pop esi
    pop ecx
    pop ebx
    ret
.branch_473:
    mov edx, ecx
    mov ebx, esi
    call FUNCTION_2F224
    cmp eax, -1
    jne short .branch_48f
    mov dword [STATE_1EE0], 0xa
    pop esi
    pop ecx
    pop ebx
    ret
.branch_48f:
    mov dword [STATE_EC740], ecx
    mov dword [STATE_EC73C], ecx
    mov dword [STATE_EC730], esi
    add ecx, esi
    xor eax, eax
    mov dword [STATE_EC744], ecx
    pop esi
    pop ecx
    pop ebx
    ret
    nop
    push ebx
    push edx
    push esi
    cmp dword [STATE_EC734], 0
    jne short .branch_4d0
    mov esi, 8
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], esi
    pop esi
    pop edx
    pop ebx
    ret
.branch_4d0:
    test byte [STATE_1EB8], 2
    je short .branch_4e0
    mov eax, dword [STATE_1EA8]
    jmp short .branch_4e5
.branch_4e0:
    mov eax, dword [STATE_1EA4]
.branch_4e5:
    cmp eax, -1
    jne short .branch_4f8
    mov dword [STATE_1EE0], 4
    pop esi
    pop edx
    pop ebx
    ret
.branch_4f8:
    call FUNCTION_2F2FC
    mov ebx, dword [STATE_EC73C]
    mov dl, byte [STATE_1EB8]
    sub eax, ebx
    test dl, 2
    je short .branch_512
    sar eax, 1
.branch_512:
    test byte [STATE_1EB8], 1
    je short .branch_51d
    sar eax, 1
.branch_51d:
    pop esi
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_524:
    push ebx
    push edx
    dec eax
    xor ebx, ebx
    xor edx, edx
    mov bl, ah
    mov dl, al
    mov eax, 0x14
    call .branch_1f4
    mov eax, edx
    call .branch_1f4
    mov eax, ebx
    mov edx, 0xd0
    call .branch_1f4
    mov ebx, 1
    mov dword [STATE_1EC4], edx
    mov dword [STATE_EC734], ebx
    xor eax, eax
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_564:
    push ebx
    push ecx
    push edx
    push esi
    dec eax
    xor edx, edx
    xor ebx, ebx
    mov dl, ah
    mov bl, al
    mov eax, 0x48
    call .branch_1f4
    mov eax, ebx
    call .branch_1f4
    mov eax, edx
    call .branch_1f4
    cmp dword [STATE_EC738], strict dword 0x201
    jl short .branch_5bf
    mov eax, dword [STATE_1EC0]
    imul eax, dword [STATE_1EBC]
    cmp eax, strict dword 0x55f0
    jbe short .branch_5bf
    mov eax, 0x90
    mov esi, 0xffff
    call .branch_1f4
    mov dword [STATE_1EC4], esi
    jmp short .branch_5d4
.branch_5bf:
    mov eax, 0x1c
    mov ecx, 0xd0
    call .branch_1f4
    mov dword [STATE_1EC4], ecx
.branch_5d4:
    mov dword [STATE_EC734], 1
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_5e8:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, eax
    test byte [STATE_1EB8], 2
    je short .branch_616
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    mov esi, 0xd5
    mov ecx, 0xb6
    mov dword [STATE_1EC4], esi
    lea ebx, [eax - 1]
    jmp short .branch_629
.branch_616:
    lea ebx, [edx - 1]
    mov edx, 0xd0
    mov ecx, 0xc6
    mov dword [STATE_1EC4], edx
.branch_629:
    test byte [STATE_1EB8], 1
    je short .branch_639
    mov edx, 0x20
    jmp short .branch_63b
.branch_639:
    xor edx, edx
.branch_63b:
    movzx esi, bh
    mov eax, ecx
    call .branch_1f4
    mov eax, edx
    and ebx, strict dword 0xff
    call .branch_1f4
    mov eax, ebx
    call .branch_1f4
    mov eax, esi
    mov edi, 1
    call .branch_1f4
    mov dword [STATE_EC734], edi
    xor eax, eax
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push esi
    push edi
    push ebp
    mov edi, eax
    mov esi, edx
    cmp dword [STATE_EC734], 0
    je short .branch_6b6
    call .branch_28
    mov ebp, dword [STATE_1EC4]
    cmp ebp, strict dword 0xffff
    jne short .branch_69e
    call .branch_170
    jmp short .branch_6a5
.branch_69e:
    mov eax, ebp
    call .branch_1f4
.branch_6a5:
    call .branch_1ec
    xor eax, eax
    mov dword [STATE_EC734], eax
    mov dword [STATE_EC740], eax
.branch_6b6:
    mov eax, edi
    mov edx, esi
    call .branch_444
    cmp eax, -1
    je near .branch_742
    mov eax, dword [esp + 0x10]
    call .branch_354
    mov eax, ecx
    call .branch_234
    mov eax, dword [esp + 0x14]
    mov ecx, dword [STATE_1EA0]
    mov edx, 0x21
    mov dword [STATE_EC72C], eax
    mov edi, dword [ecx*4 + AUDIO_IRQ_MASKS]
    sub eax, eax
    in al, dx
    and eax, edi
    out dx, al
    mov eax, 0xd1
    call .branch_1f4
    mov edx, esi
    mov eax, esi
    sar edx, 0x1f
    idiv ebx
    mov ebp, dword [STATE_EC738]
    mov dword [STATE_1EB4], eax
    cmp ebp, strict dword 0x200
    jge short .branch_726
    call .branch_524
    jmp short .branch_740
.branch_726:
    cmp ebp, strict dword 0x400
    jge short .branch_73b
    call .branch_564
    xor eax, eax
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_73b:
    call .branch_5e8
.branch_740:
    xor eax, eax
.branch_742:
    pop ebp
    pop edi
    pop esi
    ret 8
.branch_748:
    push ebx
    mov ebx, edx
    mov edx, dword [STATE_1EC8]
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    pop ebx
    ret
    nop
.branch_764:
    push edx
    mov edx, dword [STATE_1EC8]
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    pop edx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push edx
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_798
    jbe short .branch_79d
    cmp eax, 6
    je short .branch_7d0
    jmp near .branch_811
.branch_798:
    cmp eax, 2
    jne short .branch_811
.branch_79d:
    mov edx, dword [STATE_1EC8]
    mov al, 4
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, eax
    and edx, 0xf
    and eax, strict dword 0xf0
    shl edx, 4
    add edx, eax
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    pop edx
    pop ebx
    ret
.branch_7d0:
    mov edx, dword [STATE_1EC8]
    mov al, 0x32
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, dword [STATE_1EC8]
    mov ebx, eax
    mov al, 0x33
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    lea edx, [ebx + eax]
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    pop edx
    pop ebx
    ret
.branch_811:
    mov edx, 0xb
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], edx
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    cmp eax, strict dword 0xff
    jle short .branch_833
    mov eax, 0xff
.branch_833:
    test eax, eax
    jge short .branch_83b
    xor ebx, ebx
    jmp short .branch_83d
.branch_83b:
    mov ebx, eax
.branch_83d:
    mov eax, dword [STATE_1ECC]
    mov edx, ebx
    xor ecx, ecx
    cmp eax, 4
    jb short .branch_854
    jbe short .branch_859
    cmp eax, 6
    je short .branch_880
    jmp short .branch_8b8
.branch_854:
    cmp eax, 2
    jne short .branch_8b8
.branch_859:
    mov ebx, edx
    and ebx, strict dword 0xf0
    sar edx, 4
    add ebx, edx
    mov edx, dword [STATE_1EC8]
    mov al, 4
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    jmp short .branch_8c8
.branch_880:
    mov edx, dword [STATE_1EC8]
    mov al, 0x32
    add edx, 4
    and ebx, strict dword 0xf8
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, 0x33
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    jmp short .branch_8c8
.branch_8b8:
    mov edx, 0xb
    mov ecx, 0xffffffff
    mov dword [STATE_1EE0], edx
.branch_8c8:
    mov eax, ecx
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push edx
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_8e8
    jbe short .branch_8ed
    cmp eax, 6
    je short .branch_920
    jmp near .branch_961
.branch_8e8:
    cmp eax, 2
    jne short .branch_961
.branch_8ed:
    mov edx, dword [STATE_1EC8]
    mov al, 0x26
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, eax
    and edx, 0xf
    and eax, strict dword 0xf0
    shl edx, 4
    add edx, eax
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    pop edx
    pop ebx
    ret
.branch_920:
    mov edx, dword [STATE_1EC8]
    mov al, 0x34
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, dword [STATE_1EC8]
    mov ebx, eax
    mov al, 0x35
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    lea edx, [ebx + eax]
    mov eax, edx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    pop edx
    pop ebx
    ret
.branch_961:
    mov edx, 0xb
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], edx
    pop edx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    cmp eax, strict dword 0xff
    jle short .branch_983
    mov eax, 0xff
.branch_983:
    test eax, eax
    jge short .branch_98b
    xor ebx, ebx
    jmp short .branch_98d
.branch_98b:
    mov ebx, eax
.branch_98d:
    mov eax, dword [STATE_1ECC]
    mov edx, ebx
    xor ecx, ecx
    cmp eax, 4
    jb short .branch_9a4
    jbe short .branch_9a9
    cmp eax, 6
    je short .branch_9d0
    jmp short .branch_a08
.branch_9a4:
    cmp eax, 2
    jne short .branch_a08
.branch_9a9:
    mov ebx, edx
    and ebx, strict dword 0xf0
    sar edx, 4
    add ebx, edx
    mov edx, dword [STATE_1EC8]
    mov al, 0x26
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    jmp short .branch_a18
.branch_9d0:
    mov edx, dword [STATE_1EC8]
    mov al, 0x34
    add edx, 4
    and ebx, strict dword 0xf8
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, 0x35
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    jmp short .branch_a18
.branch_a08:
    mov edx, 0xb
    mov ecx, 0xffffffff
    mov dword [STATE_1EE0], edx
.branch_a18:
    mov eax, ecx
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_a20:
    push ebx
    push ecx
    push edx
    sub esp, 0x18
    cmp dword [STATE_1EC8], -1
    jne short .branch_a61
    mov eax, esp
    call .branch_c84
    test eax, eax
    jne short .branch_a61
    mov eax, dword [esp]
    mov ecx, dword [esp + 4]
    xor ebx, ebx
    mov dword [STATE_1EC8], eax
    mov dword [STATE_1ECC], ebx
    cmp ecx, 1
    jae short .branch_a58
    cmp ecx, 6
    ja short .branch_a61
.branch_a58:
    mov eax, dword [esp + 4]
    mov dword [STATE_1ECC], eax
.branch_a61:
    cmp dword [STATE_1EC8], -1
    je short .branch_a82
    mov edx, dword [STATE_1ECC]
    lea eax, [edx*4]
    add eax, edx
    mov eax, dword [eax*4 + CODE_26824]
    jmp short .branch_a84
.branch_a82:
    xor eax, eax
.branch_a84:
    add esp, 0x18
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    push edx
    call .branch_a20
    test eax, eax
    je near .branch_b0b
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_aad
    jbe short .branch_ab2
    cmp eax, 6
    je short .branch_ad1
    pop edx
    ret
.branch_aad:
    cmp eax, 2
    jne short .branch_b0b
.branch_ab2:
    mov edx, dword [STATE_1EC8]
    mov al, 4
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov dword [STATE_1ED8], eax
    pop edx
    ret
.branch_ad1:
    mov edx, dword [STATE_1EC8]
    mov al, 0x32
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, dword [STATE_1EC8]
    mov dword [STATE_1ED8], eax
    mov al, 0x33
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov dword [STATE_1EDC], eax
.branch_b0b:
    pop edx
    ret
    lea eax, [byte eax + 0]
.branch_b10:
    push ebx
    push edx
    call .branch_a20
    test eax, eax
    je short .branch_b83
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_b2f
    jbe short .branch_b34
    cmp eax, 6
    je short .branch_b47
    pop edx
    pop ebx
    ret
.branch_b2f:
    cmp eax, 2
    jne short .branch_b83
.branch_b34:
    mov edx, dword [STATE_1EC8]
    mov al, 4
    add edx, 4
    mov ebx, dword [STATE_1ED8]
    jmp short .branch_b76
.branch_b47:
    mov edx, dword [STATE_1EC8]
    mov al, 0x32
    add edx, 4
    mov ebx, dword [STATE_1ED8]
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, 0x33
    add edx, 4
    mov ebx, dword [STATE_1EDC]
.branch_b76:
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
.branch_b83:
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push edx
    call .branch_a20
    test eax, eax
    je near .branch_c07
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_ba9
    jbe short .branch_bae
    cmp eax, 6
    je short .branch_bcd
    pop edx
    ret
.branch_ba9:
    cmp eax, 2
    jne short .branch_c07
.branch_bae:
    mov edx, dword [STATE_1EC8]
    mov al, 0x26
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov dword [STATE_1ED0], eax
    pop edx
    ret
.branch_bcd:
    mov edx, dword [STATE_1EC8]
    mov al, 0x34
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov edx, dword [STATE_1EC8]
    mov dword [STATE_1ED0], eax
    mov al, 0x35
    add edx, 4
    out dx, al
    mov edx, dword [STATE_1EC8]
    add edx, 5
    sub eax, eax
    in al, dx
    mov dword [STATE_1ED4], eax
.branch_c07:
    pop edx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push edx
    call .branch_a20
    test eax, eax
    je short .branch_c7f
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_c2b
    jbe short .branch_c30
    cmp eax, 6
    je short .branch_c43
    pop edx
    pop ebx
    ret
.branch_c2b:
    cmp eax, 2
    jne short .branch_c7f
.branch_c30:
    mov edx, dword [STATE_1EC8]
    mov al, 0x26
    add edx, 4
    mov ebx, dword [STATE_1ED0]
    jmp short .branch_c72
.branch_c43:
    mov edx, dword [STATE_1EC8]
    mov al, 0x34
    add edx, 4
    mov ebx, dword [STATE_1ED0]
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, 0x35
    add edx, 4
    mov ebx, dword [STATE_1ED4]
.branch_c72:
    out dx, al
    mov edx, dword [STATE_1EC8]
    mov al, bl
    add edx, 5
    out dx, al
.branch_c7f:
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_c84:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x10
    mov esi, eax
    mov dword [eax], 0xffffffff
    mov dword [eax + 4], 0xffffffff
    mov dword [eax + 8], 0xffffffff
    mov dword [eax + 0xc], 0xffffffff
    mov dword [eax + 0x10], 0xffffffff
    mov dword [eax + 0x14], 0xffffffff
    mov eax, STATE_AD0
    call FUNCTION_2F3C3
    mov edx, eax
    test eax, eax
    jne short .branch_cdd
    mov edx, 1
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], edx
    jmp near .branch_e72
.branch_cdd:
    mov eax, esi
    add eax, 0x10
    mov dword [esp + 0xc], eax
    mov eax, esi
    add eax, 8
    mov dword [esp], eax
    mov eax, esi
    add eax, 0x14
    mov dword [esp + 4], eax
    mov eax, esi
    add eax, 4
    lea edi, [esi + 0xc]
    mov dword [esp + 8], eax
.branch_d03:
    mov ah, byte [edx]
    test ah, ah
    je near .branch_e31
    lea ebx, [edx + 1]
    cmp ah, 0x20
    jne short .branch_d19
    mov edx, ebx
    jmp short .branch_d03
.branch_d19:
    xor eax, eax
    mov al, byte [edx]
    call FUNCTION_2F414
    mov cl, byte [ebx]
    inc cl
    movzx ebp, cl
    mov ch, byte [ebp + STATE_14A0]
    mov edx, ebx
    test ch, 0x10
    jne short .branch_d50
    mov ebx, 6
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], ebx
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_d50:
    cmp al, 0x48
    jb short .branch_d76
    jbe near .branch_ded
    cmp al, 0x50
    jb short .branch_d6d
    jbe near .branch_e02
    cmp al, 0x54
    je short .branch_dc2
    jmp near .branch_e17
.branch_d6d:
    cmp al, 0x49
    je short .branch_d9d
    jmp near .branch_e17
.branch_d76:
    cmp al, 0x41
    jb near .branch_e17
    jbe short .branch_d89
    cmp al, 0x44
    je short .branch_db1
    jmp near .branch_e17
.branch_d89:
    push esi
    push strict dword STATE_AD8
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
    jmp near .branch_dd5
.branch_d9d:
    mov ebp, dword [esp]
    push ebp
    push strict dword STATE_ADC
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
    jmp short .branch_dd5
.branch_db1:
    push edi
    push strict dword STATE_ADC
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
    jmp short .branch_dd5
.branch_dc2:
    mov eax, dword [esp + 8]
    push eax
    push strict dword STATE_ADC
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
.branch_dd5:
    mov al, byte [edx]
    xor ebx, ebx
    inc al
    mov bl, al
    test byte [ebx + STATE_14A0], 0x10
    je near .branch_d03
    inc edx
    jmp short .branch_dd5
.branch_ded:
    mov eax, dword [esp + 0xc]
    push eax
    push strict dword STATE_ADC
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
    jmp short .branch_dd5
.branch_e02:
    mov ecx, dword [esp + 4]
    push ecx
    push strict dword STATE_AD8
    push ebx
    call FUNCTION_2F466
    add esp, 0xc
    jmp short .branch_dd5
.branch_e17:
    mov edx, 6
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], edx
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_e31:
    mov ebx, dword [esi + 4]
    xor edx, edx
    xor eax, eax
    cmp ebx, -1
    jne short .branch_e42
    mov eax, 5
.branch_e42:
    cmp dword [esi + 0xc], -1
    jne short .branch_e4d
    mov eax, 4
.branch_e4d:
    cmp dword [esi + 8], -1
    jne short .branch_e58
    mov eax, 3
.branch_e58:
    cmp dword [esi], -1
    jne short .branch_e62
    mov eax, 2
.branch_e62:
    test eax, eax
    je short .branch_e70
    mov edx, 0xffffffff
    mov dword [STATE_1EE0], eax
.branch_e70:
    mov eax, edx
.branch_e72:
    add esp, 0x10
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    cmp dword [STATE_1EB0], 0
    je short .branch_ecf
    call .branch_3f0
    call .branch_b10
    call .branch_170
    mov eax, dword [STATE_1EA0]
    mov cx, word [STATE_EC74E]
    mov ebx, dword [STATE_EC74A]
    mov eax, dword [eax*4 + AUDIO_IRQ_VECTORS]
    call FUNCTION_2586B
    xor ebx, ebx
    mov dword [STATE_EC734], ebx
    xor eax, eax
    mov dword [STATE_EC740], ebx
    call .branch_f78
    mov dword [STATE_1EB0], ebx
.branch_ecf:
    mov eax, dword [esp + 0xc]
    mov dword [STATE_1E98], eax
    mov eax, dword [esp + 0x10]
    mov dword [STATE_1E9C], eax
    mov eax, dword [esp + 0x14]
    mov dword [STATE_1EA0], eax
    mov eax, dword [esp + 0x18]
    mov dword [STATE_1EA4], eax
    mov eax, dword [esp + 0x1c]
    mov dword [STATE_1EA8], eax
    mov eax, dword [esp + 0x20]
    mov dword [STATE_1EAC], eax
    xor eax, eax
    pop ecx
    pop ebx
    ret 0x18
    push ebx
    push ecx
    mov ebx, eax
    mov ecx, edx
    mov edx, dword [STATE_1E9C]
    cmp edx, -1
    jne short .branch_f30
    mov edx, 5
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], edx
    pop ecx
    pop ebx
    ret
.branch_f30:
    lea eax, [edx*4]
    add eax, edx
    test byte [eax*4 + AUDIO_FORMAT_CAPABILITIES], 1
    setne al
    and eax, strict dword 0xff
    inc eax
    mov dword [ecx], eax
    lea eax, [edx*4]
    add eax, edx
    test byte [eax*4 + AUDIO_FORMAT_CAPABILITIES], 2
    je short .branch_f6a
    mov dword [ebx], 0x10
    xor eax, eax
    pop ecx
    pop ebx
    ret
.branch_f6a:
    mov dword [ebx], 8
    xor eax, eax
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_f78:
    mov dword [STATE_EC72C], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    push esi
    push edi
    cmp dword [STATE_1EB0], 0
    je short .branch_fd6
    call .branch_3f0
    call .branch_b10
    call .branch_170
    mov eax, dword [STATE_1EA0]
    mov cx, word [STATE_EC74E]
    mov ebx, dword [STATE_EC74A]
    mov eax, dword [eax*4 + AUDIO_IRQ_VECTORS]
    call FUNCTION_2586B
    xor ebx, ebx
    mov dword [STATE_EC734], ebx
    xor eax, eax
    mov dword [STATE_EC740], ebx
    call .branch_f78
    mov dword [STATE_1EB0], ebx
.branch_fd6:
    call .branch_170
    test eax, eax
    jne near .branch_112a
    call .branch_a20
    test eax, eax
    je short .branch_1033
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_fff
    jbe short .branch_1004
    cmp eax, 6
    je short .branch_1015
    jmp short .branch_1033
.branch_fff:
    cmp eax, 2
    jne short .branch_1033
.branch_1004:
    mov eax, 4
    call .branch_764
    mov dword [STATE_1ED8], eax
    jmp short .branch_1033
.branch_1015:
    mov eax, 0x32
    call .branch_764
    mov dword [STATE_1ED8], eax
    mov eax, 0x33
    call .branch_764
    mov dword [STATE_1EDC], eax
.branch_1033:
    xor edi, edi
    mov dword [STATE_EC734], edi
    mov eax, 0xe1
    mov dword [STATE_EC72C], edi
    mov dword [STATE_EC740], edi
    call .branch_1f4
    call .branch_124
    mov ebx, eax
    call .branch_124
    cmp ebx, -1
    je short .branch_1067
    cmp eax, -1
    jne short .branch_106e
.branch_1067:
    mov eax, 0xffffffff
    jmp short .branch_1073
.branch_106e:
    shl ebx, 8
    add eax, ebx
.branch_1073:
    mov dword [STATE_EC738], eax
    mov eax, 0x2af8
    call .branch_234
    xor eax, eax
    call .branch_354
    mov edx, dword [STATE_1EA8]
    cmp edx, -1
    je short .branch_10af
    mov eax, edx
    call FUNCTION_2F1EC
    cmp eax, -1
    jne short .branch_10af
    mov dword [STATE_1EE0], 0xa
    jmp near .branch_112f
.branch_10af:
    mov ebx, dword [STATE_1EA4]
    cmp ebx, -1
    je short .branch_10d6
    mov eax, ebx
    call FUNCTION_2F1EC
    cmp eax, -1
    jne short .branch_10d6
    mov dword [STATE_1EE0], 0xa
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_10d6:
    mov eax, dword [STATE_1EA0]
    mov ebx, dword [eax*4 + AUDIO_IRQ_VECTORS]
    test ebx, ebx
    jne short .branch_10fc
    mov esi, 9
    mov eax, 0xffffffff
    mov dword [STATE_1EE0], esi
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_10fc:
    mov eax, ebx
    call GET_INTERRUPT_VECTOR
    mov ecx, cs
    mov dword [STATE_EC74A], eax
    mov eax, ebx
    mov ebx, CODE_2699C
    mov word [STATE_EC74E], dx
    call FUNCTION_2586B
    mov ecx, 1
    xor eax, eax
    mov dword [STATE_1EB0], ecx
.branch_112a:
    mov dword [STATE_1EE0], eax
.branch_112f:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    push esi
    call .branch_28
    mov edx, dword [STATE_1EC4]
    cmp edx, strict dword 0xffff
    jne short .branch_1156
    call .branch_170
    jmp short .branch_115d
.branch_1156:
    mov eax, edx
    call .branch_1f4
.branch_115d:
    xor ebx, ebx
    call .branch_1ec
    mov dword [STATE_EC734], ebx
    mov dword [STATE_EC740], ebx
    call .branch_a20
    test eax, eax
    je short .branch_11be
    mov eax, dword [STATE_1ECC]
    cmp eax, 4
    jb short .branch_118c
    jbe short .branch_1191
    cmp eax, 6
    je short .branch_119e
    jmp short .branch_11be
.branch_118c:
    cmp eax, 2
    jne short .branch_11be
.branch_1191:
    mov eax, 4
    mov edx, dword [STATE_1ED8]
    jmp short .branch_11b9
.branch_119e:
    mov eax, 0x32
    mov edx, dword [STATE_1ED8]
    call .branch_748
    mov eax, 0x33
    mov edx, dword [STATE_1EDC]
.branch_11b9:
    call .branch_748
.branch_11be:
    call .branch_170
    mov eax, dword [STATE_1EA0]
    mov cx, word [STATE_EC74E]
    mov ebx, dword [STATE_EC74A]
    mov eax, dword [eax*4 + AUDIO_IRQ_VECTORS]
    xor esi, esi
    call FUNCTION_2586B
    mov dword [STATE_EC734], esi
    mov dword [STATE_EC740], esi
    mov dword [STATE_EC72C], esi
    mov dword [STATE_1EB0], esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
