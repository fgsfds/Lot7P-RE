bits 32

; Copy floating conversion text into the result descriptor.
copy_floating_result:
    push ebx
    mov ebx, edx
    test byte [edx + 0x14], 1
    jne short .branch_42
.branch_9:
    cmp byte [eax], 0
    je short .branch_1b
    cmp byte [eax], 0x65
    je short .branch_1b
    cmp byte [eax], 0x45
    je short .branch_1b
    inc eax
    jmp short .branch_9
.branch_1b:
    mov edx, eax
    dec eax
    cmp byte [ebx + 0x15], 0x47
    je short .branch_2a
    cmp byte [ebx + 0x15], 0x67
    jne short .branch_32
.branch_2a:
    cmp byte [eax], 0x30
    jne short .branch_32
    dec eax
    jmp short .branch_2a
.branch_32:
    cmp byte [eax], 0x2e
    je short .branch_38
    inc eax
.branch_38:
    mov bl, byte [edx]
    inc edx
    mov byte [eax], bl
    inc eax
    test bl, bl
    jne short .branch_38
.branch_42:
    pop ebx
    ret
