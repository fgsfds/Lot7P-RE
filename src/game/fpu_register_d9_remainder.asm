bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_d9_remainder:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_20
    dd CODE_BASE + .branch_4a
    dd CODE_BASE + .branch_91
    dd CODE_BASE + .branch_9e
    dd TABLE_TARGET_4
    dd TABLE_TARGET_5
    dd CODE_BASE + .branch_f6
    dd CODE_BASE + .branch_103
.branch_20:
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3A219
    and eax, 7
    mov dx, word ds:[ebp + 4]
    and dx, 0xb8ff
    or dh, byte cs:[eax + CLASSIFICATION_FLAGS]
    mov word ds:[ebp + 4], dx
    jmp dword ds:[ebp + 0x76]
.branch_4a:
    lea eax, [edi + ebp + 0x1c]
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    lea edx, [edi + ebp + 0x1c]
    call FUNCTION_3A3E8
    jmp dword ds:[ebp + 0x76]
.branch_91:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3AAF4
    jmp dword ds:[ebp + 0x76]
.branch_9e:
    lea ebx, [edi + ebp + 0x1c]
    push dword [ebx]
    push dword [ebx + 4]
    push dword [ebx + 6]
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A8D3
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea ebx, [edi + ebp + 0x1c]
    pop dword [ebx + 6]
    pop dword [ebx + 4]
    pop dword [ebx]
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A8DD
    jmp near FUNCTION_37E90
.branch_f6:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A8D3
    jmp dword ds:[ebp + 0x76]
.branch_103:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A8DD
    jmp dword ds:[ebp + 0x76]
    jmp dword cs:[ebx*4 + CODE_38FCE]
