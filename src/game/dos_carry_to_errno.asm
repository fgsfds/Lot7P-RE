bits 32

; Map DOS carry/error AX to the runtime error state while preserving the returned error.
dos_carry_to_errno:
.branch_0:
    jae short .branch_10
    and eax, strict dword 0xffff
    push eax
    call FUNCTION_2E97F
    pop eax
    jmp short .branch_12
.branch_10:
    db 0x2b, 0xc0 ; sub eax, eax (load-form encoding)
.branch_12:
    ret
