bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_df_group:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_181
    dd TABLE_TARGET_1
    dd TABLE_TARGET_2
    dd TABLE_TARGET_3
    dd TABLE_TARGET_4
    dd TABLE_TARGET_5
    dd TABLE_TARGET_6
    dd TABLE_TARGET_7
.branch_20:
    lea edx, [edi + ebp + 0x1c]
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    lea eax, [edi + ebp + 0x1c]
    db 0x8b, 0xd8 ; mov ebx, eax (load-form encoding)
    call FUNCTION_3A000
    jmp dword ds:[ebp + 0x76]
    lea esi, [edi + ebp + 0x1c]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea ebx, [edi + ebp + 0x1c]
    mov eax, dword [esi]
    mov dword [ebx], eax
    mov eax, dword [esi + 4]
    mov dword [ebx + 4], eax
    mov ax, word [esi + 8]
    db 0x66, 0x8b, 0xd0 ; mov dx, ax (load-form encoding)
    and dx, 0x8000
    or dx, 0x3fff
    mov word [ebx + 8], dx
    and ax, 0x7fff
    sub ax, 0x3fff
    cwde
    db 0x8b, 0xd6 ; mov edx, esi (load-form encoding)
    call FUNCTION_39B63
    jmp near FUNCTION_37E90
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3A219
    and eax, 7
    mov dx, word ds:[ebp + 4]
    and dx, 0xb8ff
    or dh, byte cs:[eax + CLASSIFICATION_FLAGS]
    mov word ds:[ebp + 4], dx
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    mov dx, word ds:[ebp]
    and dx, 0xc00
    call FUNCTION_39E72
    jmp near FUNCTION_37E90
    db 0x8b, 0xf7 ; mov esi, edi (load-form encoding)
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    lea eax, [edi + ebp + 0x1c]
    mov cx, word [eax + 8]
    call FUNCTION_39B63
    db 0x8b, 0xfe ; mov edi, esi (load-form encoding)
    lea ebx, [edi + ebp + 0x1c]
    db 0x8b, 0xd0 ; mov edx, eax (load-form encoding)
    cwde
    db 0x3b, 0xc2 ; cmp eax, edx (load-form encoding)
    je short .branch_14f
    db 0xa, 0xed ; or ch, ch (load-form encoding)
    jns short .branch_140
    db 0x66, 0x2b, 0xd2 ; sub dx, dx (load-form encoding)
    db 0x66, 0x2b, 0xc9 ; sub cx, cx (load-form encoding)
    jmp short .branch_14d
.branch_140:
    mov dx, 0x7fff
    mov cx, word [ebx + 8]
    and cx, 0x8000
.branch_14d:
    jmp short .branch_175
.branch_14f:
    mov dx, word [ebx + 8]
    db 0x66, 0x8b, 0xca ; mov cx, dx (load-form encoding)
    and cx, 0x8000
    and dx, 0x7fff
    db 0x66, 0x3, 0xd0 ; add dx, ax (load-form encoding)
    jns short .branch_175
    db 0xa, 0xe4 ; or ah, ah (load-form encoding)
    jns short .branch_171
    db 0x66, 0x2b, 0xd2 ; sub dx, dx (load-form encoding)
    db 0x66, 0x2b, 0xc9 ; sub cx, cx (load-form encoding)
    jmp short .branch_175
.branch_171:
    mov dx, 0x7fff
.branch_175:
    db 0x66, 0xb, 0xd1 ; or dx, cx (load-form encoding)
    mov word [ebx + 8], dx
    jmp near FUNCTION_37E90
.branch_181:
    mov ax, word ds:[ebp + 4]
    db 0x8b, 0xec ; mov ebp, esp (load-form encoding)
    mov word [ebp + 0x28], ax
    jmp near FUNCTION_37E90
