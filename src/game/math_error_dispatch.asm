bits 32

; Dispatch math errors through the runtime callback and error-result records.
math_error_dispatch:
.branch_0:
    push ebx
    mov ebx, edx
    call .branch_a
    pop ebx
    ret
.branch_a:
    push ecx
    push esi
    push ebp
    mov ebp, esp
    sub esp, 0x20
    mov ecx, eax
    mov eax, dword [edx]
    mov dword [ebp - 0x18], eax
    mov eax, dword [edx + 4]
    mov dword [ebp - 0x14], eax
    mov eax, dword [ebx]
    mov dword [ebp - 0x10], eax
    mov eax, dword [ebx + 4]
    mov dword [ebp - 0xc], eax
    test cl, 0x40
    je short .branch_36
    mov esi, 1
    jmp short .branch_70
.branch_36:
    test cl, 0x80
    je short .branch_42
    mov esi, 2
    jmp short .branch_70
.branch_42:
    test ch, 1
    je short .branch_4e
    mov esi, 3
    jmp short .branch_70
.branch_4e:
    test ch, 8
    je short .branch_5a
    mov esi, 4
    jmp short .branch_70
.branch_5a:
    test ch, 2
    je short .branch_66
    mov esi, 6
    jmp short .branch_70
.branch_66:
    test ch, 4
    je short .branch_70
    mov esi, 5
.branch_70:
    mov eax, ecx
    and eax, 0x1f
    mov eax, dword [eax*4 + STATE_3778]
    mov dword [ebp - 0x20], esi
    mov dword [ebp - 0x1c], eax
    test ch, 0x10
    je short .branch_94
    fld qword [STATE_15AC]
    fchs
    fstp qword [ebp - 8]
    jmp short .branch_d4
.branch_94:
    test ch, 0x20
    je short .branch_a0
    xor eax, eax
    mov dword [ebp - 8], eax
    jmp short .branch_d1
.branch_a0:
    test ch, 0x40
    je short .branch_b5
    mov dword [ebp - 8], 0
    mov dword [ebp - 4], 0x3ff00000
    jmp short .branch_d4
.branch_b5:
    test ch, 0x80
    je short .branch_c9
    mov eax, dword [STATE_15AC]
    mov dword [ebp - 8], eax
    mov eax, dword [STATE_15B0]
    jmp short .branch_d1
.branch_c9:
    mov eax, dword [ebx]
    mov dword [ebp - 8], eax
    mov eax, dword [ebx + 4]
.branch_d1:
    mov dword [ebp - 4], eax
.branch_d4:
    lea eax, [ebp - 0x20]
    call FUNCTION_3B362
    leave
    pop esi
    pop ecx
    ret
