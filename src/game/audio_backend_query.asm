bits 32

; Audio/library operation at retail campaign 0x268ac; retain dispatch, state widths, I/O, callbacks, shared exits, and padding instructions.
audio_backend_query:
; 13 symbolic dispatch code pointers
    dd CODE_BASE + .branch_42
    dd CODE_BASE + .branch_55
    dd CODE_BASE + .branch_5b
    dd CODE_BASE + .branch_61
    dd CODE_BASE + .branch_67
    dd CODE_BASE + .branch_6d
    dd CODE_BASE + .branch_73
    dd CODE_BASE + .branch_79
    dd CODE_BASE + .branch_7f
    dd CODE_BASE + .branch_85
    dd CODE_BASE + .branch_8b
    dd CODE_BASE + .branch_91
    dd CODE_BASE + .branch_9b
.branch_34:
    inc eax
    cmp eax, 0xc
    ja short .branch_a1
    jmp dword cs:[eax*4 + CODE_268AC]
.branch_42:
    mov eax, dword [STATE_1EE0]
    inc eax
    cmp eax, 0xc
    ja short .branch_a1
    jmp dword cs:[eax*4 + CODE_268AC]
.branch_55:
    mov eax, STATE_8D0
    ret
.branch_5b:
    mov eax, STATE_8E4
    ret
.branch_61:
    mov eax, STATE_90C
    ret
.branch_67:
    mov eax, STATE_94C
    ret
.branch_6d:
    mov eax, STATE_98C
    ret
.branch_73:
    mov eax, STATE_9D0
    ret
.branch_79:
    mov eax, STATE_9F4
    ret
.branch_7f:
    mov eax, STATE_A28
    ret
.branch_85:
    mov eax, STATE_A48
    ret
.branch_8b:
    mov eax, STATE_A5C
    ret
.branch_91:
    mov eax, 0xffffffff
    jmp near FUNCTION_2F1B0
.branch_9b:
    mov eax, STATE_A78
    ret
.branch_a1:
    mov eax, STATE_AAC
    ret
    nop
