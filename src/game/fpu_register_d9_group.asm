bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_d9_group:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_20
    dd TABLE_TARGET_1
    dd TABLE_TARGET_2
    dd TABLE_TARGET_3
    dd TABLE_TARGET_4
    dd TABLE_TARGET_5
    dd TABLE_TARGET_6
    dd TABLE_TARGET_7
.branch_20:
    jmp near FUNCTION_37E90
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395B4
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_399E8
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3977A
    jmp near FUNCTION_38084
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    call FUNCTION_3977A
    jmp near FUNCTION_38032
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_395A6
    jmp dword ds:[ebp + 0x76]
    lea eax, [edi + ebp + 0x1c]
    lea edx, [esi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    lea eax, [esi + ebp + 0x1c]
    lea edx, [edi + ebp + 0x1c]
    lea ebx, [edi + ebp + 0x1c]
    call FUNCTION_39813
    jmp dword ds:[ebp + 0x76]
    movzx edi, word cs:[edi + STACK_PREVIOUS_OFFSETS]
    mov bx, word cs:[edi + STACK_TOP_BITS]
    and word ds:[ebp + 4], 0xc7ff
    or word ds:[ebp + 4], bx
    mov bx, word cs:[edi + TAG_MASKS]
    and word ds:[ebp + 8], bx
    mov eax, dword [esi + ebp + 0x1c]
    mov dword [edi + ebp + 0x1c], eax
    mov eax, dword [esi + ebp + 0x20]
    mov dword [edi + ebp + 0x20], eax
    mov ax, word [esi + ebp + 0x24]
    mov word [edi + ebp + 0x24], ax
    jmp near FUNCTION_37E90
    lea ebx, [edi + ebp + 0x1c]
    lea esi, [esi + ebp + 0x1c]
    mov eax, dword [esi]
    xchg dword [ebx], eax
    mov dword [esi], eax
    mov eax, dword [esi + 4]
    xchg dword [ebx + 4], eax
    mov dword [esi + 4], eax
    mov ax, word [esi + 8]
    xchg word [ebx + 8], ax
    mov word [esi + 8], ax
    jmp near FUNCTION_37E90
    jmp dword cs:[ebx*4 + CODE_38B10]
