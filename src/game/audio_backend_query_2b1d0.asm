bits 32

; Audio/library operation at retail campaign 0x2b1d0; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query_2b1d0:
; 5 symbolic dispatch code pointers
    dd CODE_BASE + .branch_24
    dd CODE_BASE + .branch_24
    dd CODE_BASE + .branch_39
    dd CODE_BASE + .branch_3f
    dd CODE_BASE + .branch_45
.branch_14:
    add eax, 2
    cmp eax, 4
    ja short .branch_4b
    jmp dword cs:[eax*4 + CODE_2B1D0]
.branch_24:
    mov eax, dword [STATE_1FE4]
    add eax, 2
    cmp eax, 4
    ja short .branch_4b
    jmp dword cs:[eax*4 + CODE_2B1D0]
.branch_39:
    mov eax, STATE_DBC
    ret
.branch_3f:
    mov eax, STATE_DC8
    ret
.branch_45:
    mov eax, STATE_DEC
    ret
.branch_4b:
    mov eax, STATE_E14
    ret
    lea eax, [byte eax + 0]
.branch_54:
    push ebx
    push ecx
    push edx
    cmp eax, dword [STATE_1FDC]
    jne short .branch_68
    cmp dword [STATE_1FD0], 0
    jne short .branch_7c
.branch_68:
    mov edx, 2
    mov eax, 0xfffffffe
    mov dword [STATE_1FE4], edx
    pop edx
    pop ecx
    pop ebx
    ret
.branch_7c:
    pushfd
    pop eax
    cli
    mov edx, 0x61
    mov ebx, eax
    sub eax, eax
    in al, dx
    and eax, strict dword 0xfc
    xor ecx, ecx
    out dx, al
    mov dword [STATE_1FD0], ecx
    mov dword [STATE_EF1C0], ecx
    mov dword [STATE_EF1C8], ecx
    mov eax, ebx
    mov dword [STATE_EF1C4], ecx
    push eax
    popfd
    cmp dword [STATE_1FD4], 0
    je short .branch_c1
    mov eax, dword [STATE_EF1BC]
    call dword [STATE_1FD4]
.branch_c1:
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
    nop
.branch_c8:
    push ebx
    push ecx
    mov ecx, eax
    mov ebx, edx
    mov eax, dword [STATE_1FDC]
    call .branch_54
    mov dword [STATE_EF1CC], ecx
    test ecx, ecx
    je short .branch_129
    xor eax, eax
    mov word [STATE_EEFBC], ax
    mov eax, edx
    mov edx, 2
.branch_f1:
    add edx, 0xa
    mov word [edx + STATE_EEFB2], ax
    add eax, ebx
    mov word [edx + STATE_EEFB4], ax
    add eax, ebx
    mov word [edx + STATE_EEFB6], ax
    add eax, ebx
    mov word [edx + STATE_EEFB8], ax
    add eax, ebx
    mov word [edx + STATE_EEFBA], ax
    add eax, ebx
    cmp edx, strict dword 0x200
    jne short .branch_f1
.branch_129:
    pop ecx
    pop ebx
    ret
    push ebx
    push edx
    push esi
    mov edx, dword [STATE_1FD0]
    test edx, edx
    je near .branch_1c4
    cmp dword [STATE_EF1CC], 0
    je short .branch_15e
    xor ebx, ebx
    mov bl, byte [edx]
    lea eax, [edx + 1]
    mov ebx, dword [nosplit ebx*2 + STATE_EEFBA]
    mov dword [STATE_1FD0], eax
    sar ebx, 0x10
    jmp short .branch_169
.branch_15e:
    lea eax, [edx + 2]
    movsx ebx, word [edx]
    mov dword [STATE_1FD0], eax
.branch_169:
    cmp ebx, dword [STATE_EF1C4]
    je short .branch_1ab
    mov dword [STATE_EF1C4], ebx
    test ebx, ebx
    je short .branch_19d
    mov edx, 0x43
    mov al, 0xb6
    out dx, al
    mov edx, 0x42
    mov al, bl
    sar ebx, 8
    out dx, al
    mov al, bl
    out dx, al
    mov edx, 0x61
    sub eax, eax
    in al, dx
    or al, 3
    jmp short .branch_1aa
.branch_19d:
    mov edx, 0x61
    sub eax, eax
    in al, dx
    and eax, strict dword 0xfc
.branch_1aa:
    out dx, al
.branch_1ab:
    mov esi, dword [STATE_EF1C0]
    dec esi
    mov dword [STATE_EF1C0], esi
    jne short .branch_1c4
    mov eax, dword [STATE_1FDC]
    call .branch_54
.branch_1c4:
    pop esi
    pop edx
    pop ebx
    ret
    push ecx
    push esi
    push edi
    push ebp
    mov ecx, eax
    cmp edx, dword [STATE_EF1C8]
    jge short .branch_1eb
    mov ebp, 1
    mov eax, 0xfffffffe
    mov dword [STATE_1FE4], ebp
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
.branch_1eb:
    mov eax, dword [STATE_1FDC]
    call .branch_54
    mov edi, dword [STATE_1FDC]
    inc edi
    mov dword [STATE_1FDC], edi
    cmp edi, 1
    jge short .branch_211
    mov dword [STATE_1FDC], 1
.branch_211:
    pushfd
    pop eax
    cli
    mov esi, dword [ecx]
    mov dword [STATE_EF1C0], esi
    cmp dword [STATE_EF1CC], 0
    jne short .branch_22b
    sar dword [STATE_EF1C0], 1
.branch_22b:
    mov dword [STATE_EF1C8], edx
    add ecx, 6
    mov dword [STATE_EF1BC], ebx
    mov dword [STATE_1FD0], ecx
    push eax
    popfd
    mov eax, dword [STATE_1FDC]
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
    push ebx
    push edx
    mov edx, eax
    mov ebx, dword [STATE_1FDC]
    xor eax, eax
    cmp edx, ebx
    jne short .branch_26a
    cmp dword [STATE_EF1C0], 0
    jle short .branch_26a
    mov eax, 1
.branch_26a:
    pop edx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    mov dword [STATE_1FD4], eax
    ret
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp
    mov edx, dword [STATE_1FE0]
    test edx, edx
    je short .branch_2ae
    je short .branch_2a6
    mov eax, dword [STATE_1FDC]
    call .branch_54
    mov eax, dword [STATE_1FD8]
    xor ecx, ecx
    call FUNCTION_24E4E
    mov dword [STATE_1FE0], ecx
.branch_2a6:
    xor esi, esi
    mov dword [STATE_1FE4], esi
.branch_2ae:
    mov eax, 1
    mov edx, 0x3c
    mov ebx, 2
    mov ebp, 1
    call .branch_c8
    xor ecx, ecx
    mov eax, dword [STATE_1FDC]
    mov edx, 0x8c
    call .branch_54
    mov eax, CODE_2B2FC
    xor edi, edi
    call FUNCTION_24D4B
    mov dword [STATE_1FD8], eax
    call FUNCTION_24EB2
    mov dword [STATE_1FD4], edi
    mov dword [STATE_1FE0], ebp
    mov dword [STATE_1FE4], edi
    xor eax, eax
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
    lea eax, [byte eax + 0]
    push ebx
    push ecx
    cmp dword [STATE_1FE0], 0
    je short .branch_333
    mov eax, dword [STATE_1FDC]
    call .branch_54
    mov eax, dword [STATE_1FD8]
    xor ebx, ebx
    call FUNCTION_24E4E
    mov dword [STATE_1FE0], ebx
.branch_333:
    xor ecx, ecx
    xor eax, eax
    mov dword [STATE_1FE4], ecx
    pop ecx
    pop ebx
    ret
