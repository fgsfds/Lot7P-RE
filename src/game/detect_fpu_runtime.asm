bits 32

; Probe x87 availability and publish the runtime detection flags.
detect_fpu_runtime:
    push edx
    cmp byte [FPU_KIND], 0
    jne short .branch_3d
    xor dl, dl
    mov byte [FPU_PRESENT], dl
    db 0x2b, 0xc0 ; sub eax, eax (original register encoding)
    push eax
    fninit
    fnstcw word [esp]
    pop eax
    db 0x8a, 0xc4 ; mov al, ah (original register encoding)
    cmp al, 3
    jne short .branch_28
    call BIND_FPU_RUNTIME
    mov dl, al
.branch_28:
    cmp byte [STATE_2760], 0
    jne short .branch_3d
    mov byte [FPU_KIND], dl
    mov byte [FPU_PRESENT], dl
.branch_3d:
    pop edx
    ret
