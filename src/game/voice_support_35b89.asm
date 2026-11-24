bits 32

; Poll the voice delay port with the original LOOPNE flags contract.
voice_support_35b89:
    push ecx
    push edx
    mov ecx, 0x15
    mov dx, word [VOICE_DELAY_PORT]
.branch_e:
    in al, dx
    loopne .branch_e
    pop edx
    pop ecx
    ret
