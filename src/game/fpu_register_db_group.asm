bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_db_group:
; Eight register-operation subdispatch code pointers
    dd TABLE_TARGET_0
    dd TABLE_TARGET_1
    dd CODE_BASE + .branch_20
    dd CODE_BASE + .branch_2c
    dd TABLE_TARGET_4
    dd TABLE_TARGET_5
    dd TABLE_TARGET_6
    dd TABLE_TARGET_7
.branch_20:
    and word ds:[ebp + 4], 0x7f00
    jmp near FUNCTION_37E90
.branch_2c:
    mov word ds:[ebp], 0x33f
    mov word ds:[ebp + 4], 0
    mov word ds:[ebp + 8], 0xffff
    lea edx, [EMULATOR_DISPATCH]
    mov dword ds:[ebp + 0x76], edx
    db 0x2b, 0xff ; sub edi, edi (load-form encoding)
    jmp near FUNCTION_37E90
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    mov bx, word cs:[esi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[esi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    jmp near FUNCTION_37E90
    mov eax, dword [edi + ebp + 0x1c]
    mov dword [esi + ebp + 0x1c], eax
    mov eax, dword [edi + ebp + 0x20]
    mov dword [esi + ebp + 0x20], eax
    mov ax, word [edi + ebp + 0x24]
    mov word [esi + ebp + 0x24], ax
    mov bx, word cs:[esi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    jmp near FUNCTION_37E90
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3977A
    jmp near FUNCTION_38084
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3977A
    jmp near FUNCTION_38032
    mov eax, dword [edi + ebp + 0x1c]
    mov dword [esi + ebp + 0x1c], eax
    mov eax, dword [edi + ebp + 0x20]
    mov dword [esi + ebp + 0x20], eax
    mov ax, word [edi + ebp + 0x24]
    mov word [esi + ebp + 0x24], ax
    mov bx, word cs:[esi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    jmp near FUNCTION_38049
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_395B4
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [esi + ebp + 0x1c]
    call FUNCTION_399E8
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov bx, word cs:[edi + EMPTY_TAG_MASKS]
    or word ds:[ebp + 8], bx
    movzx edi, word cs:[edi + STACK_NEXT_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    jmp dword ds:[ebp + 0x76]
    jmp dword cs:[ebx*4 + CODE_39260]
