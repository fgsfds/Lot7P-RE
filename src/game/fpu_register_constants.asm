bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_constants:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_20
    dd CODE_BASE + .branch_63
    dd CODE_BASE + .branch_a8
    dd CODE_BASE + .branch_ed
    dd CODE_BASE + .branch_132
    dd CODE_BASE + .branch_177
    dd CODE_BASE + .branch_1bc
    dd TABLE_TARGET_7
.branch_20:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov dword [esi], eax
    mov dword [esi + 4], 0x80000000
    mov word [esi + 8], 0x3fff
    jmp near FUNCTION_37E90
.branch_63:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    mov dword [esi], 0xcd1b8afe
    mov dword [esi + 4], 0xd49a784b
    mov word [esi + 8], 0x4000
    jmp near FUNCTION_37E90
.branch_a8:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    mov dword [esi], 0x5c17f0bc
    mov dword [esi + 4], 0xb8aa3b29
    mov word [esi + 8], 0x3fff
    jmp near FUNCTION_37E90
.branch_ed:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    mov dword [esi], 0x2168c235
    mov dword [esi + 4], 0xc900daa2
    mov word [esi + 8], 0x4000
    jmp near FUNCTION_37E90
.branch_132:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    mov dword [esi], 0xfbcff799
    mov dword [esi + 4], 0x9a209a84
    mov word [esi + 8], 0x3ffd
    jmp near FUNCTION_37E90
.branch_177:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    mov dword [esi], 0xd1cf79ac
    mov dword [esi + 4], 0xb17217f7
    mov word [esi + 8], 0x3ffe
    jmp near FUNCTION_37E90
.branch_1bc:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    lea esi, [edi + ebp + 0x1c]
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
    mov dword [esi], eax
    mov dword [esi + 4], eax
    mov word [esi + 8], ax
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + CODE_37B34]
    or word ds:[ebp + 8], bx
    jmp near FUNCTION_37E90
    jmp dword cs:[ebx*4 + CODE_38DAC]
