bits 32

; Store ES, CS, SS, DS, FS, and GS in the six-word register record.
save_segment_registers:
    push edx
    mov edx, eax
    mov eax, cs
    mov word [edx + 2], ax
    mov eax, ds
    mov word [edx + 6], ax
    mov eax, es
    mov word [edx], ax
    mov eax, ss
    mov word [edx + 4], ax
    mov eax, fs
    mov word [edx + 8], ax
    mov eax, gs
    mov word [edx + 0xa], ax
    pop edx
    ret
