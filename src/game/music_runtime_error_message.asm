bits 32

; Select a music runtime error string through the nineteen-entry relocated dispatch table.
music_runtime_error_message:
    dd CODE_BASE + .branch_6a
    dd CODE_BASE + .branch_61
    dd CODE_BASE + .branch_73
    dd CODE_BASE + .branch_7c
    dd CODE_BASE + .branch_85
    dd CODE_BASE + .branch_8e
    dd CODE_BASE + .branch_97
    dd CODE_BASE + .branch_a0
    dd CODE_BASE + .branch_a9
    dd CODE_BASE + .branch_b2
    dd CODE_BASE + .branch_bb
    dd CODE_BASE + .branch_c4
    dd CODE_BASE + .branch_cd
    dd CODE_BASE + .branch_d6
    dd CODE_BASE + .branch_df
    dd CODE_BASE + .branch_e8
    dd CODE_BASE + .branch_f1
    dd CODE_BASE + .branch_fa
    dd CODE_BASE + .branch_103
.branch_4c:
    push ebp
    mov ebp, esp
    inc eax
    cmp eax, 0x12
    ja near .branch_10c
    jmp dword cs:[eax*4 + MUSIC_ERROR_DISPATCH]
.branch_61:
    mov eax, STATE_FFC
    mov esp, ebp
    pop ebp
    ret
.branch_6a:
    mov eax, STATE_1000
    mov esp, ebp
    pop ebp
    ret
.branch_73:
    mov eax, STATE_101C
    mov esp, ebp
    pop ebp
    ret
.branch_7c:
    mov eax, STATE_1030
    mov esp, ebp
    pop ebp
    ret
.branch_85:
    mov eax, STATE_104C
    mov esp, ebp
    pop ebp
    ret
.branch_8e:
    mov eax, STATE_1068
    mov esp, ebp
    pop ebp
    ret
.branch_97:
    mov eax, STATE_107C
    mov esp, ebp
    pop ebp
    ret
.branch_a0:
    mov eax, STATE_109C
    mov esp, ebp
    pop ebp
    ret
.branch_a9:
    mov eax, STATE_10C8
    mov esp, ebp
    pop ebp
    ret
.branch_b2:
    mov eax, STATE_10E8
    mov esp, ebp
    pop ebp
    ret
.branch_bb:
    mov eax, STATE_1104
    mov esp, ebp
    pop ebp
    ret
.branch_c4:
    mov eax, STATE_1124
    mov esp, ebp
    pop ebp
    ret
.branch_cd:
    mov eax, STATE_1140
    mov esp, ebp
    pop ebp
    ret
.branch_d6:
    mov eax, STATE_1170
    mov esp, ebp
    pop ebp
    ret
.branch_df:
    mov eax, STATE_1194
    mov esp, ebp
    pop ebp
    ret
.branch_e8:
    mov eax, STATE_11B0
    mov esp, ebp
    pop ebp
    ret
.branch_f1:
    mov eax, STATE_11CC
    mov esp, ebp
    pop ebp
    ret
.branch_fa:
    mov eax, STATE_11EC
    mov esp, ebp
    pop ebp
    ret
.branch_103:
    mov eax, STATE_11F8
    mov esp, ebp
    pop ebp
    ret
.branch_10c:
    mov eax, STATE_1208
    mov esp, ebp
    pop ebp
    ret
