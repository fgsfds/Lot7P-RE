bits 32

; Audio/library operation at retail campaign 0x28d40; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_28d40:
; 4 symbolic dispatch code pointers
    dd CODE_BASE + .branch_1e
    dd CODE_BASE + .branch_31
    dd CODE_BASE + .branch_37
    dd CODE_BASE + .branch_3d
.branch_10:
    inc eax
    cmp eax, 3
    ja short .branch_43
    jmp dword cs:[eax*4 + CODE_28D40]
.branch_1e:
    mov eax, dword [STATE_1F60]
    inc eax
    cmp eax, 3
    ja short .branch_43
    jmp dword cs:[eax*4 + CODE_28D40]
.branch_31:
    mov eax, STATE_C34
    ret
.branch_37:
    mov eax, STATE_C48
    ret
.branch_3d:
    mov eax, STATE_C68
    ret
.branch_43:
    mov eax, STATE_C7C
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    sub esp, 4
    mov ebp, dword [STATE_1F4C]
    xor edx, edx
    mov esi, dword [STATE_1F44]
    mov dword [esp], edx
    lea ebx, [esi + 2]
    lea edi, [esi + 1]
.branch_6c:
    mov edx, edi
    sub eax, eax
    in al, dx
    test al, 0x40
    jne near .branch_fb
    mov eax, dword [STATE_EC798]
    inc eax
    mov edx, esi
    mov cl, byte [eax - 1]
    mov dword [STATE_EC798], eax
    mov al, cl
    out dx, al
    mov eax, dword [STATE_1F48]
    mov edx, ebx
    out dx, al
    mov al, 4
    out dx, al
    mov eax, dword [STATE_1F5C]
    dec eax
    mov dword [STATE_1F5C], eax
    jne short .branch_6c
    mov eax, dword [STATE_1F58]
    mov ecx, dword [STATE_EC7A4]
    mov ebp, dword [STATE_1F4C]
    mov edx, dword [STATE_1F50]
    add ecx, eax
    inc ebp
    mov dword [STATE_EC7A4], ecx
    cmp ebp, edx
    jl short .branch_d4
    mov eax, dword [STATE_EC7A0]
    xor ebp, ebp
    mov dword [STATE_EC7A4], eax
.branch_d4:
    mov ecx, 1
    mov eax, dword [STATE_1F58]
    mov dword [STATE_1F4C], ebp
    mov dword [STATE_1F5C], eax
    mov eax, dword [STATE_EC7A4]
    mov dword [esp], ecx
    mov dword [STATE_EC798], eax
    jmp near .branch_6c
.branch_fb:
    cmp dword [esp], 1
    jne short .branch_110
    cmp dword [STATE_EC790], 0
    je short .branch_110
    call dword [STATE_EC790]
.branch_110:
    mov ebp, dword [STATE_1F4C]
    add esp, 4
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_120:
    push ebx
    push edx
    cmp dword [STATE_EC794], 0
    je short .branch_167
    mov eax, dword [STATE_EC79C]
    call FUNCTION_24E4E
    mov al, 0x80
    mov edx, dword [STATE_1F44]
    out dx, al
    mov edx, dword [STATE_1F44]
    mov eax, dword [STATE_1F48]
    add edx, 2
    out dx, al
    mov edx, dword [STATE_1F44]
    mov al, 4
    add edx, 2
    xor ebx, ebx
    out dx, al
    mov dword [STATE_EC794], ebx
    mov dword [STATE_EC7A0], ebx
.branch_167:
    pop edx
    pop ebx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ecx
    cmp dword [STATE_EC794], 0
    jne short .branch_188
    mov ecx, 2
    mov eax, 0xfffffffe
    mov dword [STATE_1F60], ecx
    pop ecx
    ret
.branch_188:
    mov eax, dword [STATE_EC798]
    sub eax, dword [STATE_EC7A4]
    pop ecx
    ret
    lea eax, [byte eax + 0]
    push esi
    push ebp
    mov esi, eax
    cmp dword [STATE_EC794], 0
    je short .branch_1aa
    call .branch_120
.branch_1aa:
    mov dword [STATE_EC7A0], esi
    mov dword [STATE_EC7A4], esi
    mov dword [STATE_EC798], esi
    mov dword [STATE_1F54], edx
    mov eax, edx
    add esi, edx
    sar edx, 0x1f
    idiv ebx
    mov dword [STATE_EC790], ecx
    xor ebp, ebp
    mov dword [STATE_1F50], ebx
    mov dword [STATE_1F4C], ebp
    mov dword [STATE_EC7A8], esi
    mov dword [STATE_1F58], eax
    mov dword [STATE_1F5C], eax
    mov dword [STATE_EC794], 1
    mov eax, CODE_28D8C
    mov edx, 0x1f4
    mov ebx, 1
    xor ecx, ecx
    call FUNCTION_24D4B
    mov dword [STATE_EC79C], eax
    call FUNCTION_24EB2
    xor eax, eax
    pop ebp
    pop esi
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    mov eax, 0x1b58
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    xor eax, eax
    ret
    nop
    push ebx
    push ecx
    push edx
    mov ebx, eax
    cmp dword [STATE_1F40], 0
    je short .branch_269
    call .branch_120
    mov edx, dword [STATE_1F44]
    mov eax, dword [STATE_1F48]
    add edx, 2
    xor ecx, ecx
    out dx, al
    mov dword [STATE_EC794], ecx
    xor eax, eax
    mov dword [STATE_EC7A0], ecx
    call .branch_278
    mov dword [STATE_1F40], ecx
.branch_269:
    mov dword [STATE_1F44], ebx
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_278:
    mov dword [STATE_EC790], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    mov eax, dword [eax + 0xc]
    inc dword [eax]
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
.branch_288:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 4
    mov esi, eax
    mov eax, CODE_28FC0
    mov edx, 0x8c
    mov ebx, 1
    mov ecx, esp
    call FUNCTION_24D4B
    mov ebx, eax
    call FUNCTION_24EB2
    lea edx, [esi + 2]
    mov al, 4
    xor edi, edi
    out dx, al
    mov dword [esp], edi
    cmp dword [esp], 4
    jge short .branch_2c6
.branch_2c0:
    cmp dword [esp], 4
    jl short .branch_2c0
.branch_2c6:
    mov eax, ebx
    lea edx, [esi + 1]
    call FUNCTION_24E4E
    sub eax, eax
    in al, dx
    test al, 0x40
    jne short .branch_315
    mov ecx, 0x20
    lea ebx, [esi + 2]
.branch_2df:
    mov al, 0x80
    mov edx, esi
    out dx, al
    mov eax, dword [STATE_1F48]
    mov edx, ebx
    out dx, al
    mov al, 4
    out dx, al
    mov al, 0x80
    mov edx, esi
    out dx, al
    mov eax, dword [STATE_1F48]
    mov edx, ebx
    out dx, al
    mov al, 4
    sub ecx, 2
    out dx, al
    test ecx, ecx
    jg short .branch_2df
    lea edx, [esi + 1]
    sub eax, eax
    in al, dx
    test al, 0x40
    je short .branch_315
    mov edi, 1
.branch_315:
    mov eax, dword [STATE_1F48]
    lea edx, [esi + 2]
    out dx, al
    mov eax, edi
    add esp, 4
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
.branch_32c:
    push edx
    mov edx, dword [STATE_1F44]
    mov eax, STATE_CA0
    call FUNCTION_2F490
    test eax, eax
    je short .branch_350
    mov edx, 0x3bc
    mov eax, 1
    jmp near .branch_3f6
.branch_350:
    mov eax, STATE_CA4
    call FUNCTION_2F490
    test eax, eax
    je short .branch_370
    mov edx, 0x378
    mov eax, 1
    mov dword [STATE_1F44], edx
    pop edx
    ret
.branch_370:
    mov eax, STATE_CA8
    call FUNCTION_2F490
    test eax, eax
    je short .branch_390
    mov edx, 0x278
    mov eax, 1
    mov dword [STATE_1F44], edx
    pop edx
    ret
.branch_390:
    mov eax, 0x3bc
    call .branch_288
    test eax, eax
    je short .branch_3b0
    mov edx, 0x3bc
    mov eax, 1
    mov dword [STATE_1F44], edx
    pop edx
    ret
.branch_3b0:
    mov eax, 0x378
    call .branch_288
    test eax, eax
    je short .branch_3d0
    mov edx, 0x378
    mov eax, 1
    mov dword [STATE_1F44], edx
    pop edx
    ret
.branch_3d0:
    mov eax, 0x278
    call .branch_288
    test eax, eax
    je short .branch_3f0
    mov edx, 0x278
    mov eax, 1
    mov dword [STATE_1F44], edx
    pop edx
    ret
.branch_3f0:
    mov edx, dword [STATE_1F44]
.branch_3f6:
    mov dword [STATE_1F44], edx
    pop edx
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    push edi
    cmp dword [STATE_1F40], 0
    je short .branch_43c
    call .branch_120
    mov edx, dword [STATE_1F44]
    mov eax, dword [STATE_1F48]
    add edx, 2
    xor ebx, ebx
    out dx, al
    mov dword [STATE_EC794], ebx
    xor eax, eax
    mov dword [STATE_EC7A0], ebx
    call .branch_278
    mov dword [STATE_1F40], ebx
.branch_43c:
    mov eax, STATE_CAC
    call FUNCTION_2F490
    test eax, eax
    je short .branch_456
    mov dword [STATE_1F48], 0xe
    jmp short .branch_460
.branch_456:
    mov dword [STATE_1F48], 0xc
.branch_460:
    call .branch_32c
    test eax, eax
    jne short .branch_47e
    mov edi, 1
    mov eax, 0xfffffffe
    mov dword [STATE_1F60], edi
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.branch_47e:
    mov edx, dword [STATE_1F44]
    mov al, 4
    add edx, 2
    out dx, al
    xor eax, eax
    mov dword [STATE_EC794], eax
    mov ecx, 1
    mov dword [STATE_EC790], eax
    mov dword [STATE_EC7A0], eax
    mov dword [STATE_1F60], eax
    mov dword [STATE_1F40], ecx
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
    push edx
    call .branch_120
    mov edx, dword [STATE_1F44]
    mov eax, dword [STATE_1F48]
    add edx, 2
    out dx, al
    xor edx, edx
    mov dword [STATE_EC794], edx
    mov dword [STATE_EC7A0], edx
    mov dword [STATE_EC790], edx
    mov dword [STATE_1F40], edx
    pop edx
    ret
