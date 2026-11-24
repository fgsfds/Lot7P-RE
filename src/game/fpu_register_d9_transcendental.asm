bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_d9_transcendental:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_20
    dd CODE_BASE + .branch_2d
    dd CODE_BASE + .branch_74
    dd TABLE_TARGET_3
    dd TABLE_TARGET_4
    dd TABLE_TARGET_5
    dd CODE_BASE + .branch_c0
    dd CODE_BASE + .branch_e1
.branch_20:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A920
    jmp dword ds:[ebp + 0x76]
.branch_2d:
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
    call FUNCTION_3A401
    jmp dword ds:[ebp + 0x76]
.branch_74:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A8EA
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
.branch_c0:
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    jmp near FUNCTION_37E90
.branch_e1:
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    jmp near FUNCTION_37E90
    jmp dword cs:[ebx*4 + CODE_38EB6]
