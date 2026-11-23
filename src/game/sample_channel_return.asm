bits 32

; Shared channel setup return: release locals and restore four saved registers.
; Shared tail expects 0x14 bytes of locals and saved EBP/EDI/ESI/ECX.
sample_channel_return:
    add esp, 0x14
    pop ebp
    pop edi
    pop esi
    pop ecx
    ret
