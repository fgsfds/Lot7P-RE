bits 32

; Music runtime operation at original retail campaign entry 0x316d0; preserve channel fields, callbacks, and record ordering.
music_operation_316d0:
    push ebp
    mov ebp, esp
    push ebx
    push ecx
    push edx
    mov ah, 1
    xor edx, edx
    mov byte [MUSIC_RUNTIME_ACTIVE], ah
    mov byte [MUSIC_RUNTIME_FLAG], ah
    mov eax, MUSIC_CHANNELS
    jmp short .branch_3f
.branch_1d:
    add eax, 0x21
    mov byte [eax - 0xe], 0
    mov byte [eax - 0xd], 0
    mov byte [eax - 0xc], 0x40
    mov byte [eax - 5], 0x7f
    mov word [eax - 0x10], 0xff
    mov byte [eax - 7], 1
    inc edx
    mov byte [eax - 0xb], 0
.branch_3f:
    cmp edx, 0x20
    jl short .branch_1d
    mov eax, STATE_F5B3C
    xor edx, edx
    jmp short .branch_8a
.branch_4d:
    mov byte [eax], 0
    mov byte [eax + 1], 0x64
    mov word [eax + 2], 0x400
    mov dword [eax + 6], 0
    mov byte [eax + 0xb], 0
    mov byte [eax + 0xc], 0
    mov byte [eax + 0xd], 0
    mov byte [eax + 0xe], 0
    mov byte [eax + 0xf], 0
    mov byte [eax + 0x10], 0
    mov ebx, edx
    mov byte [eax + 0xa], 0x10
    add eax, 0x12
    sar ebx, 4
    inc edx
    mov word [eax - 0xe], bx
.branch_8a:
    cmp edx, 0x20
    jl short .branch_4d
    mov ecx, 4
    xor edx, edx
    mov eax, STATE_F5D7C
    mov word [STATE_F5D80], dx
    mov edx, 0xff00ff
    call FUNCTION_23A30
    mov eax, CODE_33424
    call FUNCTION_3564C
    test eax, eax
    jne short .branch_c8
    mov eax, CODE_3338C
    call FUNCTION_35614
    test eax, eax
    je short .branch_cd
.branch_c8:
    mov eax, 8
.branch_cd:
    lea esp, [ebp - 0xc]
    pop edx
    pop ecx
    pop ebx
    pop ebp
    ret
    lea eax, [byte eax + 0]
