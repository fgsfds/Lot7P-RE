bits 32

; x87 register dispatch and operation handlers; retain tag, TOP, condition-code, and shared continuation contracts.
fpu_register_d9_misc:
; Eight register-operation subdispatch code pointers
    dd CODE_BASE + .branch_20
    dd CODE_BASE + .branch_2d
    dd TABLE_TARGET_2
    dd TABLE_TARGET_3
    dd CODE_BASE + .branch_3a
    dd CODE_BASE + .branch_6b
    dd TABLE_TARGET_6
    dd TABLE_TARGET_7
.branch_20:
    lea eax, [edi + ebp + 0x1c]
    xor byte [eax + 9], 0x80
    jmp near FUNCTION_37E90
.branch_2d:
    lea eax, [edi + ebp + 0x1c]
    and byte [eax + 9], 0x7f
    jmp near FUNCTION_37E90
.branch_3a:
    mov eax, dword cs:[CODE_37AD8]
    mov dword ds:[ebp + 0x6c], eax
    mov eax, dword cs:[CODE_37ADC]
    mov dword ds:[ebp + 0x70], eax
    mov ax, word cs:[CODE_37AE0]
    mov word ds:[ebp + 0x74], ax
    lea eax, [edi + ebp + 0x1c]
    lea edx, [ebp + 0x6c]
    call FUNCTION_3977A
    jmp near FUNCTION_38084
.branch_6b:
    lea eax, [edi + ebp + 0x1c]
    call FUNCTION_3A2FA
    jmp near FUNCTION_37E90
    jmp dword cs:[ebx*4 + CODE_38B91]
