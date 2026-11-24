bits 32

; Runtime floating helper at retail campaign 3AEFEh; retain original widths and shared exits.
runtime_float_3aefe:
.branch_0:
    push esi
    mov esi, ebx
    test ecx, ecx
    jne short .branch_15
    test ebx, ebx
    jg short .branch_15
    mov byte [eax], 0x30
    inc eax
    mov byte [eax], 0x2e
    inc eax
    jmp short FUNCTION_3AEFC
.branch_15:
    test esi, esi
    jle short .branch_27
    cmp byte [edx], 0
    je short .branch_27
    dec esi
    mov bl, byte [edx]
    inc edx
    mov byte [eax], bl
    inc eax
    jmp short .branch_15
.branch_27:
    test esi, esi
    jle short .branch_32
    dec esi
    mov byte [eax], 0x30
    inc eax
    jmp short .branch_27
.branch_32:
    mov byte [eax], 0x2e
    inc eax
    test ecx, ecx
    jle short .branch_48
.branch_3a:
    test esi, esi
    je short .branch_48
    dec ecx
    inc esi
    mov byte [eax], 0x30
    inc eax
    test ecx, ecx
    jne short .branch_3a
.branch_48:
    test ecx, ecx
    jle short FUNCTION_3AEFC
.branch_4c:
    cmp byte [edx], 0
    je short .branch_5c
    dec ecx
    mov bl, byte [edx]
    inc edx
    mov byte [eax], bl
    inc eax
    test ecx, ecx
    jne short .branch_4c
.branch_5c:
    test ecx, ecx
    je short FUNCTION_3AEFC
    dec ecx
    mov byte [eax], 0x30
    inc eax
    jmp short .branch_5c
