bits 32

; Campaign-only formatter callback. Store DL through the cursor and advance its count.
%if CAMPAIGN
campaign_buffer_emit_byte:
    push ebx
    mov bl, dl
    mov edx, [eax]
    inc dword [eax]
    mov [edx], bl
    inc dword [eax + 0x10]
    pop ebx
    ret
%endif
