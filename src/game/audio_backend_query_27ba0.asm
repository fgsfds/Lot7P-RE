bits 32

; Audio/library operation at retail campaign 0x27ba0; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_27ba0:
; 9 symbolic dispatch code pointers
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_34
    dd CODE_BASE + .branch_49
    dd CODE_BASE + .branch_4f
    dd CODE_BASE + .branch_55
    dd CODE_BASE + .branch_5f
    dd CODE_BASE + .branch_65
    dd CODE_BASE + .branch_6b
    dd CODE_BASE + .branch_71
.branch_24:
    add eax, 2
    cmp eax, 8
    ja short .branch_77
    jmp dword cs:[eax*4 + CODE_27BA0]
.branch_34:
    mov eax, dword [STATE_1F1C]
    add eax, 2
    cmp eax, 8
    ja short .branch_77
    jmp dword cs:[eax*4 + CODE_27BA0]
.branch_49:
    mov eax, STATE_AE0
    ret
.branch_4f:
    mov eax, STATE_AF8
    ret
.branch_55:
    mov eax, 0xffffffff
    jmp near FUNCTION_2F1B0
.branch_5f:
    mov eax, STATE_B10
    ret
.branch_65:
    mov eax, STATE_B30
    ret
.branch_6b:
    mov eax, STATE_B54
    ret
.branch_71:
    mov eax, STATE_B68
    ret
.branch_77:
    mov eax, STATE_B8C
    ret
    lea eax, [byte eax + 0]
.branch_80:
    push ebx
    push edx
    sub esp, 0x1c
    mov edx, 0xbc00
    mov ebx, 0x3f3f
    mov eax, 0x2f
    mov word [esp], dx
    mov word [esp + 4], bx
    mov edx, esp
    mov ebx, esp
    call FUNCTION_25F43
    cmp word [esp], 0xbc00
    je short .branch_c0
    mov ebx, 1
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], ebx
    jmp short .branch_f8
.branch_c0:
    xor edx, edx
    xor eax, eax
    mov dx, word [esp + 4]
    mov ax, word [esp + 8]
    xor eax, edx
    xor edx, edx
    mov dx, word [esp + 0xc]
    xor eax, edx
    cmp eax, strict dword 0x4d56
    je short .branch_f6
    mov edx, 1
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], edx
    add esp, 0x1c
    pop edx
    pop ebx
    ret
.branch_f6:
    xor eax, eax
.branch_f8:
    add esp, 0x1c
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_100:
    push ebx
    push edx
    sub esp, 0x1c
    mov edx, 0xbc02
    mov eax, 0x2f
    mov ebx, esp
    mov word [esp], dx
    mov edx, esp
    call FUNCTION_25F43
    cmp word [esp], 0x4d56
    je short .branch_133
    mov edx, 1
    xor eax, eax
    mov dword [STATE_1F1C], edx
    jmp short .branch_146
.branch_133:
    xor eax, eax
    xor edx, edx
    mov ax, word [esp + 0xc]
    mov dx, word [esp + 4]
    shl eax, 4
    add eax, edx
.branch_146:
    add esp, 0x1c
    pop edx
    pop ebx
    ret
.branch_14c:
    push ebx
    push edx
    sub esp, 0x1c
    mov edx, 0xbc03
    mov eax, 0x2f
    mov ebx, esp
    mov word [esp], dx
    mov edx, esp
    call FUNCTION_25F43
    cmp word [esp], 0x4d56
    je short .branch_17f
    mov edx, 1
    xor eax, eax
    mov dword [STATE_1F1C], edx
    jmp short .branch_192
.branch_17f:
    xor eax, eax
    xor edx, edx
    mov ax, word [esp + 0xc]
    mov dx, word [esp + 4]
    shl eax, 4
    add eax, edx
.branch_192:
    add esp, 0x1c
    pop edx
    pop ebx
    ret
.branch_198:
    push ebx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 0x1c
    mov edx, 0xbc04
    mov eax, 0x2f
    mov ebx, esp
    mov word [esp], dx
    mov edx, esp
    call FUNCTION_25F43
    cmp word [esp], 0x4d56
    je short .branch_1d4
    mov ebp, 1
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], ebp
    jmp near .branch_251
.branch_1d4:
    xor eax, eax
    mov ax, word [esp + 4]
    mov dword [STATE_1EFC], eax
    xor eax, eax
    mov ax, word [esp + 8]
    mov dword [STATE_1F00], eax
    cmp eax, 7
    jbe short .branch_20a
    mov edi, 4
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], edi
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
.branch_20a:
    cmp dword [eax*4 + AUDIO_IRQ_VECTORS_2], 0
    jne short .branch_22d
    mov esi, 3
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], esi
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
.branch_22d:
    mov eax, dword [STATE_1EFC]
    call FUNCTION_2F1EC
    cmp eax, -1
    jne short .branch_24f
    mov dword [STATE_1F1C], 2
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
.branch_24f:
    xor eax, eax
.branch_251:
    add esp, 0x1c
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_25c:
    push ebx
    push edx
    mov edx, 0x21
    mov ebx, dword [STATE_1F00]
    sub eax, eax
    in al, dx
    and eax, dword [ebx*4 + AUDIO_IRQ_MASKS_2]
    mov edx, 0x21
    out dx, al
    mov edx, dword [STATE_1EE8]
    xor dx, 0xb89
    sub eax, eax
    in al, dx
    mov edx, dword [STATE_1EE8]
    and eax, 0x40
    xor dx, 0xb89
    out dx, al
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0xf]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    or bl, 8
    xor dx, 0xb8b
    mov al, bl
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0xf], bl
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_2c4:
    push ebx
    push edx
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0xf]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    and bl, 0xf3
    xor dx, 0xb8b
    mov al, bl
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0xf], bl
    mov ebx, dword [STATE_1F00]
    mov ebx, dword [ebx*4 + AUDIO_IRQ_MASKS_2]
    mov edx, 0x21
    not ebx
    sub eax, eax
    in al, dx
    or eax, ebx
    out dx, al
    pop edx
    pop ebx
    ret
    nop
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call FUNCTION_25848
    mov edx, dword [STATE_1EE8]
    xor dx, 0xb89
    sub eax, eax
    in al, dx
    mov ebx, eax
    test al, 8
    jne short .branch_340
    mov dx, word [STATE_EC778]
    mov eax, dword [STATE_EC774]
    call FUNCTION_25850
.branch_340:
    mov al, bl
    mov edx, dword [STATE_1EE8]
    and al, 0xf7
    xor dx, 0xb89
    out dx, al
    mov edx, 0x20
    mov al, 0x20
    out dx, al
    mov eax, dword [STATE_1F0C]
    mov edx, dword [STATE_EC768]
    add edx, eax
    mov ebx, dword [STATE_EC770]
    mov dword [STATE_EC768], edx
    cmp edx, ebx
    jb short .branch_37f
    mov eax, dword [STATE_EC76C]
    mov dword [STATE_EC768], eax
.branch_37f:
    cmp dword [STATE_EC75C], 0
    je short .branch_38e
    call dword [STATE_EC75C]
.branch_38e:
    pop gs
    pop fs
    pop es
    pop ds
    popad
    iretd
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_398:
    push ebx
    mov ebx, eax
    mov eax, edx
    mov edx, dword [STATE_1EE8]
    xor edx, ebx
    out dx, al
    pop ebx
    ret
.branch_3a8:
    push edx
    mov edx, dword [STATE_1EE8]
    xor edx, eax
    sub eax, eax
    in al, dx
    pop edx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_3b8:
    push ebx
    push ecx
    push edx
    pushfd
    pop eax
    cli
    mov ebx, dword [STATE_1F04]
    mov ecx, eax
    mov bl, byte [ebx + 0xe]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    and bl, 0xbf
    xor dx, 0xb8a
    mov al, bl
    out dx, al
    mov edx, dword [STATE_1EE8]
    mov eax, dword [STATE_1F04]
    xor dx, 0x138b
    mov byte [eax + 0xe], bl
    mov al, 0x36
    out dx, al
    mov eax, dword [STATE_1F04]
    mov edx, dword [STATE_1EE8]
    mov ebx, 0x36
    xor dx, 0x1388
    mov byte [eax + 0x1a], bl
    mov al, byte [STATE_1F18]
    mov bl, byte [STATE_1F19]
    out dx, al
    mov edx, dword [STATE_1EE8]
    mov al, bl
    xor dx, 0x1388
    out dx, al
    mov eax, dword [STATE_1F04]
    mov dx, word [STATE_1F18]
    mov word [eax + 0x14], dx
    mov eax, ecx
    push eax
    popfd
    pop edx
    pop ecx
    pop ebx
    ret
.branch_440:
    push ebx
    push ecx
    push edx
    sub esp, 4
    pushfd
    pop eax
    cli
    mov ebx, dword [STATE_1F04]
    mov ecx, eax
    mov bl, byte [ebx + 0xe]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    and bl, 0x7f
    xor dx, 0xb8a
    mov al, bl
    out dx, al
    mov edx, dword [STATE_1EE8]
    mov eax, dword [STATE_1F04]
    xor dx, 0x138b
    mov byte [eax + 0xe], bl
    mov al, 0x74
    out dx, al
    mov eax, dword [STATE_1F04]
    mov ebx, 0x74
    mov edx, dword [STATE_1EFC]
    mov byte [eax + 0x1a], bl
    mov ebx, dword [STATE_1F0C]
    cmp edx, 3
    jbe short .branch_4a1
    sar ebx, 1
.branch_4a1:
    xor edx, edx
    mov dl, bh
    mov dword [esp], edx
    mov edx, dword [STATE_1EE8]
    mov al, bl
    xor dx, 0x1389
    out dx, al
    mov edx, dword [STATE_1EE8]
    mov al, byte [esp]
    xor dx, 0x1389
    out dx, al
    mov eax, dword [STATE_1F04]
    mov word [eax + 0x16], bx
    mov eax, ecx
    push eax
    popfd
    add esp, 4
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_4dc:
    push ebx
    push ecx
    push edx
    mov ebx, eax
    cmp eax, strict dword 0xfa0
    jae short .branch_4ed
    mov ebx, 0xfa0
.branch_4ed:
    cmp ebx, strict dword 0xabe0
    jbe short .branch_4fa
    mov ebx, 0xabe0
.branch_4fa:
    mov eax, 0x1234dc
    xor edx, edx
    div ebx
    mov ebx, eax
    test byte [STATE_1F10], 1
    je short .branch_51b
    mov edx, ebx
    mov eax, ebx
    sar edx, 0x1f
    db 0x2b, 0xc2 ; sub eax, edx (load-form encoding)
    sar eax, 1
    mov ebx, eax
.branch_51b:
    mov eax, 0x1234dc
    xor edx, edx
    div ebx
    mov cl, byte [STATE_1F10]
    mov edx, eax
    test cl, 1
    je short .branch_533
    shr edx, 1
.branch_533:
    mov dword [STATE_1F14], edx
    mov dword [STATE_1F18], ebx
    pop edx
    pop ecx
    pop ebx
    ret
    nop
    mov eax, dword [STATE_1F14]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push edx
    mov edx, eax
    mov eax, dword [STATE_1F04]
    mov bl, byte [eax + 0xf]
    and edx, 3
    test bl, 0xe0
    jne short .branch_563
    and dl, 0xfd
.branch_563:
    mov eax, dword [STATE_1F14]
    mov dword [STATE_1F10], edx
    call .branch_4dc
    mov eax, edx
    pop edx
    pop ebx
    ret
    push ebx
    push edx
    call .branch_2c4
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0x12]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    and ebx, 0x3f
    xor dx, 0xf8a
    mov al, bl
    out dx, al
    mov edx, dword [STATE_1F04]
    mov byte [edx + 0x12], bl
    mov edx, dword [STATE_1EE8]
    xor dx, 0x8389
    sub eax, eax
    in al, dx
    mov ebx, eax
    mov edx, dword [STATE_1EE8]
    and ebx, strict dword 0xe3
    xor dx, 0x8389
    mov al, bl
    out dx, al
    xor edx, edx
    mov dword [STATE_EC764], edx
    mov dword [STATE_EC76C], edx
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_5e0:
    push ebx
    push ecx
    push esi
    mov ecx, eax
    mov esi, edx
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0x12]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    or bl, 0x80
    xor dx, 0xf8a
    mov al, bl
    out dx, al
    mov eax, dword [STATE_1F04]
    mov edx, ecx
    mov byte [eax + 0x12], bl
    mov eax, dword [STATE_1EFC]
    mov ebx, esi
    call FUNCTION_2F224
    cmp eax, -1
    jne short .branch_630
    mov dword [STATE_1F1C], 2
    pop esi
    pop ecx
    pop ebx
    ret
.branch_630:
    mov dword [STATE_EC76C], ecx
    mov dword [STATE_EC768], ecx
    mov dword [STATE_EC760], esi
    add ecx, esi
    xor eax, eax
    mov dword [STATE_EC770], ecx
    pop esi
    pop ecx
    pop ebx
    ret
    push ebx
    push ecx
    push edx
    push esi
    cmp dword [STATE_EC764], 0
    jne short .branch_672
    mov esi, 5
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_672:
    mov eax, dword [STATE_1EFC]
    call FUNCTION_2F2FC
    test eax, eax
    jne short .branch_695
    mov ecx, 2
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], ecx
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_695:
    mov ebx, dword [STATE_EC768]
    mov dl, byte [STATE_1F10]
    sub eax, ebx
    test dl, 2
    je short .branch_6aa
    sar eax, 1
.branch_6aa:
    test byte [STATE_1F10], 1
    je short .branch_6b5
    sar eax, 1
.branch_6b5:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_6bc:
    cmp eax, strict dword 0x8bd2
    jbe short .branch_6c9
    mov eax, 1
    ret
.branch_6c9:
    cmp eax, strict dword 0x7c4a
    jbe short .branch_6d6
    mov eax, 2
    ret
.branch_6d6:
    cmp eax, strict dword 0x5d36
    jbe short .branch_6e3
    mov eax, 9
    ret
.branch_6e3:
    cmp eax, strict dword 0x45e8
    jbe short .branch_6f0
    mov eax, 0x11
    ret
.branch_6f0:
    cmp eax, strict dword 0x2e9a
    jbe short .branch_6fd
    mov eax, 0x19
    ret
.branch_6fd:
    mov eax, 4
    ret
    nop
.branch_704:
    push ebx
    push ecx
    push edx
    call .branch_3b8
    call .branch_440
    call .branch_25c
    mov edx, dword [STATE_1EE8]
    xor dx, 0x8389
    sub eax, eax
    in al, dx
    mov ebx, eax
    mov eax, dword [STATE_1F04]
    mov dl, byte [eax + 0xf]
    and ebx, strict dword 0xe3
    test dl, 0xe0
    je short .branch_745
    test byte [STATE_1F10], 2
    je short .branch_745
    or bl, 0x14
.branch_745:
    and ebx, strict dword 0xfc
    mov edx, dword [STATE_1EE8]
    mov al, bl
    xor dx, 0x8389
    or al, 3
    out dx, al
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0x12]
    and ebx, strict dword 0xff
    and ebx, 0xf
    mov cl, byte [STATE_1F10]
    or bl, 0xd0
    test cl, 1
    jne short .branch_77e
    or bl, 0x20
.branch_77e:
    mov edx, dword [STATE_1EE8]
    mov al, bl
    xor dx, 0xf8a
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0x12], bl
    mov eax, dword [STATE_1F14]
    call .branch_6bc
    mov edx, eax
    or dl, 0xe0
    mov ebx, edx
    mov edx, dword [STATE_1EE8]
    mov al, bl
    xor dx, 0xb8a
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0xe], bl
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
    mov ebp, ebx
    call .branch_2c4
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0x12]
    and ebx, strict dword 0xff
    and ebx, 0x3f
    mov eax, 0xf8a
    mov edx, ebx
    call .branch_398
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0x12], bl
    mov eax, 0x8389
    call .branch_3a8
    mov edx, eax
    mov eax, 0x8389
    and edx, strict dword 0xe3
    call .branch_398
    xor edx, edx
    mov dword [STATE_EC764], edx
    mov eax, dword [STATE_1F04]
    mov ebx, dword [esp + 0x10]
    mov dword [STATE_EC76C], edx
    mov dl, byte [eax + 0xf]
    and ebx, 3
    test dl, 0xe0
    jne short .branch_835
    and bl, 0xfd
.branch_835:
    mov eax, dword [STATE_1F14]
    mov dword [STATE_1F10], ebx
    call .branch_4dc
    mov eax, ecx
    mov edx, esi
    call .branch_4dc
    sar edx, 0x1f
    mov eax, esi
    idiv ebp
    mov dword [STATE_1F0C], eax
    mov eax, dword [esp + 0x14]
    mov edx, esi
    mov dword [STATE_EC75C], eax
    mov eax, edi
    call .branch_5e0
    cmp eax, -1
    je short .branch_878
    call .branch_704
    xor eax, eax
.branch_878:
    pop ebp
    pop edi
    pop esi
    ret 8
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    mov eax, 0xff
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    test eax, eax
    jge short .branch_88e
    xor eax, eax
.branch_88e:
    cmp eax, strict dword 0xff
    ret
    cmp dword [STATE_1F08], 0
    jne short .branch_8a3
    mov eax, 0xff
    ret
.branch_8a3:
    mov eax, 0x28a
    ret
    lea eax, [byte eax + 0]
    test eax, eax
    jge short .branch_8b2
    xor eax, eax
.branch_8b2:
    cmp eax, strict dword 0xff
    ret
    cmp dword [STATE_1F08], 0
    mov eax, 0xff
    ret
    lea eax, [byte eax + 0]
    push ebx
    mov ebx, eax
    cmp dword [STATE_1F04], 0
    jne short .branch_8f2
    call .branch_80
    test eax, eax
    jne short .branch_915
    call .branch_100
    mov dword [STATE_1F04], eax
    test eax, eax
    jne short .branch_8f2
    mov eax, 0xffffffff
    pop ebx
    ret
.branch_8f2:
    mov eax, dword [STATE_1F04]
    mov dword [edx], 2
    test byte [eax + 0xf], 0xe0
    jne short .branch_90d
    mov dword [ebx], 8
    xor eax, eax
    pop ebx
    ret
.branch_90d:
    mov dword [ebx], 0x10
    xor eax, eax
.branch_915:
    pop ebx
    ret
    nop
    mov dword [STATE_EC75C], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_920:
    push edx
    xor eax, eax
    mov dx, 0xb8b
    xor dx, ax
    in al, dx
    cmp al, 0xff
    je short .branch_944
    mov ah, al
    xor al, 0xe0
    out dx, al
    jmp near .branch_939
.branch_939:
    jmp near .branch_93e
.branch_93e:
    in al, dx
    db 0x86, 0xc4 ; xchg al, ah (load-form encoding)
    out dx, al
    sub al, ah
.branch_944:
    and eax, strict dword 0xff
    test eax, eax
    jne short .branch_954
    mov dword [STATE_1EE8], eax
    pop edx
    ret
.branch_954:
    mov eax, 0xc
    mov dx, 0xb8b
    xor dx, ax
    in al, dx
    cmp al, 0xff
    je short .branch_97a
    mov ah, al
    xor al, 0xe0
    out dx, al
    jmp near .branch_96f
.branch_96f:
    jmp near .branch_974
.branch_974:
    in al, dx
    db 0x86, 0xc4 ; xchg al, ah (load-form encoding)
    out dx, al
    sub al, ah
.branch_97a:
    and eax, strict dword 0xff
    test eax, eax
    jne short .branch_98f
    mov dword [STATE_1EE8], 0xc
    pop edx
    ret
.branch_98f:
    mov eax, 4
    mov dx, 0xb8b
    xor dx, ax
    in al, dx
    cmp al, 0xff
    je short .branch_9b5
    mov ah, al
    xor al, 0xe0
    out dx, al
    jmp near .branch_9aa
.branch_9aa:
    jmp near .branch_9af
.branch_9af:
    in al, dx
    db 0x86, 0xc4 ; xchg al, ah (load-form encoding)
    out dx, al
    sub al, ah
.branch_9b5:
    and eax, strict dword 0xff
    test eax, eax
    jne short .branch_9ca
    mov dword [STATE_1EE8], 4
    pop edx
    ret
.branch_9ca:
    mov eax, 0x100
    mov dx, 0xb8b
    xor dx, ax
    in al, dx
    cmp al, 0xff
    je short .branch_9f0
    mov ah, al
    xor al, 0xe0
    out dx, al
    jmp near .branch_9e5
.branch_9e5:
    jmp near .branch_9ea
.branch_9ea:
    in al, dx
    db 0x86, 0xc4 ; xchg al, ah (load-form encoding)
    out dx, al
    sub al, ah
.branch_9f0:
    and eax, strict dword 0xff
    test eax, eax
    jne short .branch_a05
    mov dword [STATE_1EE8], 0x100
    pop edx
    ret
.branch_a05:
    mov edx, 6
    mov eax, 0xffffffff
    mov dword [STATE_1F1C], edx
    pop edx
    ret
    nop
    push ebx
    push edx
    cmp dword [STATE_1EE4], 0
    jne near .branch_a9a
    call .branch_80
    test eax, eax
    jne near .branch_aad
    call .branch_100
    mov dword [STATE_1F04], eax
    test eax, eax
    jne short .branch_a4a
    mov eax, 0xffffffff
    pop edx
    pop ebx
    ret
.branch_a4a:
    call .branch_14c
    mov dword [STATE_1F08], eax
    test eax, eax
    jne short .branch_a60
    mov eax, 0xffffffff
    pop edx
    pop ebx
    ret
.branch_a60:
    call .branch_198
    test eax, eax
    jne short .branch_aad
    call .branch_920
    test eax, eax
    jne short .branch_aad
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0xe]
    and ebx, strict dword 0xff
    mov edx, dword [STATE_1EE8]
    or bl, 0x20
    xor dx, 0xb8a
    mov al, bl
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0xe], bl
.branch_a9a:
    mov ebx, 0xff
    xor eax, eax
    mov dword [STATE_1EF4], ebx
    mov dword [STATE_1EF8], ebx
.branch_aad:
    pop edx
    pop ebx
    nop
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    cmp dword [STATE_1EE4], 0
    je short .branch_ac5
    call .branch_bd0
.branch_ac5:
    call .branch_80
    test eax, eax
    jne near .branch_bc9
    call .branch_100
    mov dword [STATE_1F04], eax
    test eax, eax
    jne short .branch_ae9
    mov eax, 0xffffffff
    pop edx
    pop ecx
    pop ebx
    ret
.branch_ae9:
    call .branch_14c
    mov dword [STATE_1F08], eax
    test eax, eax
    jne short .branch_b00
    mov eax, 0xffffffff
    pop edx
    pop ecx
    pop ebx
    ret
.branch_b00:
    call .branch_198
    test eax, eax
    jne near .branch_bc9
    call .branch_920
    test eax, eax
    jne near .branch_bc9
    mov ebx, 0xff
    mov dword [STATE_1EEC], ebx
    mov ecx, ebx
    mov dword [STATE_1EF0], ebx
    mov dword [STATE_EC764], eax
    mov ebx, dword [STATE_1F04]
    mov dword [STATE_EC75C], eax
    mov dword [STATE_EC76C], eax
    mov bl, byte [ebx + 0xe]
    and ebx, ecx
    mov edx, dword [STATE_1EE8]
    or bl, 0x20
    xor dx, 0xb8a
    mov al, bl
    out dx, al
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0xe], bl
    mov eax, 0x2af8
    call .branch_4dc
    mov edx, dword [STATE_1F04]
    mov bl, byte [edx + 0xf]
    xor eax, eax
    test bl, 0xe0
    mov dword [STATE_1F10], eax
    mov eax, dword [STATE_1F14]
    call .branch_4dc
    mov ebx, dword [STATE_1F00]
    mov ebx, dword [ebx*4 + AUDIO_IRQ_VECTORS_2]
    mov eax, ebx
    mov ecx, cs
    call GET_INTERRUPT_VECTOR
    mov word [STATE_EC778], dx
    mov dword [STATE_EC774], eax
    mov eax, ebx
    mov ebx, CODE_27EAC
    xor edx, edx
    call FUNCTION_2586B
    mov eax, 1
    mov dword [STATE_1F1C], edx
    mov dword [STATE_1EE4], eax
    xor eax, eax
.branch_bc9:
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_bd0:
    push ebx
    push ecx
    push edx
    push esi
    cmp dword [STATE_1EE4], 0
    je near .branch_c6e
    call .branch_2c4
    mov ebx, dword [STATE_1F04]
    mov bl, byte [ebx + 0x12]
    and ebx, strict dword 0xff
    and ebx, 0x3f
    mov eax, 0xf8a
    mov edx, ebx
    call .branch_398
    mov eax, dword [STATE_1F04]
    mov byte [eax + 0x12], bl
    mov eax, 0x8389
    call .branch_3a8
    mov edx, eax
    mov eax, 0x8389
    and edx, strict dword 0xe3
    xor ebx, ebx
    call .branch_398
    mov dword [STATE_EC764], ebx
    mov eax, dword [STATE_1F00]
    mov cx, word [STATE_EC778]
    mov dword [STATE_EC76C], ebx
    mov ebx, dword [STATE_EC774]
    mov eax, dword [eax*4 + AUDIO_IRQ_VECTORS_2]
    xor esi, esi
    call FUNCTION_2586B
    mov dword [STATE_EC764], esi
    mov dword [STATE_EC76C], esi
    mov dword [STATE_EC75C], esi
    mov dword [STATE_1EE4], esi
.branch_c6e:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
