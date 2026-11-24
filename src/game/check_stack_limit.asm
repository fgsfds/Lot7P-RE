bits 32

; Compare proposed stack position and segment with runtime limits; branch to fatal reporting when required.
check_stack_limit:
    db 0x3b, 0xc4 ; cmp eax, esp (original register encoding)
    jae short .check_segment
    db 0x2b, 0xc4 ; sub eax, esp (original register encoding)
    neg eax
    cmp eax, dword [STACK_BOTTOM]
    jbe short .check_segment
    ret
.check_segment:
    mov eax, ss
    cmp ax, word [STACK_SELECTOR]
    je short STACK_OVERFLOW
    ret
