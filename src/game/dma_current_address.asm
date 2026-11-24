bits 32

; Read the current DMA address and combine page and byte/word channel units.
dma_current_address:
    push ebx
    push ecx
    push edx
    mov ecx, eax
    call DMA_VALIDATE_CHANNEL
    xor ebx, ebx
    test eax, eax
    jne short .done
    shl ecx, 5
    add ecx, strict dword DMA_CHANNELS
    cmp dword [ecx + 4], 1
    jne short .byte_channel
    mov edx, dword [ecx + 0x18]
    sub eax, eax
    in al, dx
    mov edx, dword [ecx + 0x18]
    lea ebx, [nosplit eax*2]
    sub eax, eax
    in al, dx
    shl eax, 9
    jmp short .read_page
.byte_channel:
    mov edx, dword [ecx + 0x18]
    sub eax, eax
    in al, dx
    mov edx, dword [ecx + 0x18]
    mov ebx, eax
    sub eax, eax
    in al, dx
    shl eax, 8
.read_page:
    mov edx, dword [ecx + 0x14]
    or ebx, eax
    sub eax, eax
    in al, dx
    shl eax, 0x10
    or ebx, eax
.done:
    mov eax, ebx
    pop edx
    pop ecx
    pop ebx
    ret
    nop
