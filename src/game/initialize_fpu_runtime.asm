bits 32

; Initialize x87 state and load the runtime control word.
initialize_fpu_runtime:
    push es
    push ecx
    push ebx
    push edx
    fninit
    push eax
    fnstcw word [esp]
    pop eax
    cmp ah, 3
    je short .branch_11
    inc ebp
.branch_11:
    db 0xb, 0xed ; or ebp, ebp (original register encoding)
    je short .branch_1a
    call INSTALL_FPU_HANDLER
.branch_1a:
    wait
    fninit
    wait
    fldcw word [FPU_CONTROL_WORD]
    fldz
    fldz
    fldz
    fldz
    pop edx
    pop ebx
    pop ecx
    pop es
    ret
