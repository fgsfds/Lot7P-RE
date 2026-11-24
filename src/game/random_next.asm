bits 32

; Advance the 32-bit linear congruential state and return bits 16 through 30.
random_next:
    push edx
    call RANDOM_STATE_ADDRESS
    test eax, eax
    je short .done
    imul edx, dword [eax], 0x41c64e6d
    add edx, strict dword 0x3039
    mov dword [eax], edx
    mov eax, edx
    shr eax, 0x10
    and eax, 0x7fff
.done:
    pop edx
    ret
