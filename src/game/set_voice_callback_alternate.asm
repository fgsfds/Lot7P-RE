bits 32

; Alternate callback-slot entry with the same interrupt-guarded replacement check.
set_voice_callback_alternate:
    push ebp
    mov ebp, esp
    push ebx
    mov ebx, eax
    cmp dword [eax], 0
    je short .branch_f
    test edx, edx
    jne short .branch_1a
.branch_f:
    pushfw
    cli
    mov dword [ebx], edx
    popfw
    xor eax, eax
    jmp short .branch_1f
.branch_1a:
    mov eax, 1
.branch_1f:
    lea esp, [ebp - 4]
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
