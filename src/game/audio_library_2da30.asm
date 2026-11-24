bits 32

; Audio/library operation at retail campaign 0x2da30; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_library_2da30:
.branch_0:
    push ebx
    push ecx
    push edx
    sub esp, 4
    mov dword [esp], eax
    mov ecx, dword [STATE_2728]
    mov ebx, 0xffff
    inc ecx
.branch_15:
    mov edx, ecx
    sub eax, eax
    in al, dx
    test al, 0x40
    je short .branch_23
    dec ebx
    test ebx, ebx
    ja short .branch_15
.branch_23:
    mov al, byte [esp]
    mov edx, ecx
    out dx, al
    add esp, 4
    pop edx
    pop ecx
    pop ebx
    ret
.branch_30:
    push ebx
    push ecx
    push edx
    mov eax, 0xff
    mov ecx, 0xffff
    mov ebx, dword [STATE_2728]
    call .branch_0
    inc ebx
.branch_49:
    mov edx, ebx
    sub eax, eax
    in al, dx
    test al, 0x80
    jne short .branch_66
    dec ebx
    mov edx, ebx
    sub eax, eax
    in al, dx
    cmp eax, strict dword 0xfe
    jne short .branch_65
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
.branch_65:
    inc ebx
.branch_66:
    dec ecx
    test ecx, ecx
    ja short .branch_49
    mov eax, 0xffffffff
    pop edx
    pop ecx
    pop ebx
    ret
.branch_74:
    push ebx
    push ecx
    push edx
    mov eax, 0x3f
    mov ecx, 0xffff
    mov ebx, dword [STATE_2728]
    call .branch_0
    inc ebx
.branch_8d:
    mov edx, ebx
    sub eax, eax
    in al, dx
    test al, 0x80
    jne short .branch_aa
    dec ebx
    mov edx, ebx
    sub eax, eax
    in al, dx
    cmp eax, strict dword 0xfe
    jne short .branch_a9
    xor eax, eax
    pop edx
    pop ecx
    pop ebx
    ret
.branch_a9:
    inc ebx
.branch_aa:
    dec ecx
    test ecx, ecx
    ja short .branch_8d
    mov eax, 0xfffffffe
    pop edx
    pop ecx
    pop ebx
    ret
    push edx
    mov edx, eax
    mov eax, STATE_F74
    call FUNCTION_2F4EC
    test eax, eax
    je short .branch_d3
    call FUNCTION_3489D
    mov dword [STATE_272C], eax
.branch_d3:
    mov dword [STATE_2728], edx
    mov edx, 4
.branch_de:
    call .branch_30
    test eax, eax
    jne short .branch_ee
    call .branch_74
    pop edx
    ret
.branch_ee:
    dec edx
    test edx, edx
    jg short .branch_de
    pop edx
    ret
    lea eax, [byte eax + 0]
    or al, 0x80
    call .branch_174
    mov eax, edx
    call .branch_174
    mov eax, ebx
    jmp near .branch_174
    lea eax, [byte eax + 0]
    or al, 0x90
    call .branch_174
    mov eax, edx
    call .branch_174
    mov eax, ebx
    jmp short .branch_174
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    or al, 0xa0
    call .branch_174
    mov eax, edx
    call .branch_174
    mov eax, ebx
    jmp short .branch_174
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    or al, 0xb0
    call .branch_174
    mov eax, edx
    call .branch_174
    mov eax, ebx
    jmp short .branch_174
    db 0x8b, 0xc0 ; mov eax, eax (load-form encoding)
    or al, 0xc0
    call .branch_174
    mov eax, edx
    jmp short .branch_174
    nop
    or al, 0xd0
    call .branch_174
    mov eax, edx
    jmp short .branch_174
    nop
    or al, 0xe0
    call .branch_174
    mov eax, edx
    call .branch_174
    mov eax, ebx
.branch_174:
    push ebx
    push ecx
    push edx
    sub esp, 4
    mov dword [esp], eax
    mov ecx, dword [STATE_2728]
    mov ebx, dword [STATE_272C]
    inc ecx
    test ebx, ebx
    jbe short .branch_19c
.branch_18e:
    mov edx, ecx
    sub eax, eax
    in al, dx
    test al, 0x40
    je short .branch_19c
    dec ebx
    test ebx, ebx
    ja short .branch_18e
.branch_19c:
    mov al, byte [esp]
    lea edx, [ecx - 1]
    out dx, al
    add esp, 4
    pop edx
    pop ecx
    pop ebx
    ret
