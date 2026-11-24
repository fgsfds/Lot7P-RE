bits 32

; Read the DMA count register and convert word-channel counts to bytes.
dma_remaining_count:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov edx, eax
    xor ecx, ecx
    xor eax, eax
    test edx, edx
    jl short .invalid_channel
    cmp edx, 7
    jle short .check_availability
.invalid_channel:
    mov ecx, 1
    jmp short .read_count
.check_availability:
    mov ebx, edx
    shl ebx, 5
    cmp dword [ebx + DMA_CHANNELS], 0
    jne short .read_count
    mov ecx, 2
.read_count:
    test ecx, ecx
    jne short .done
    mov ebx, DMA_CHANNELS
    shl edx, 5
    add ebx, edx
    xor al, al
    mov edx, dword [ebx + 0x10]
    out dx, al
    mov edx, dword [ebx + 0x1c]
    sub eax, eax
    in al, dx
    mov edx, dword [ebx + 0x1c]
    mov esi, eax
    sub eax, eax
    in al, dx
    shl eax, 8
    mov edi, dword [ebx + 4]
    add eax, esi
    cmp edi, 1
    jne short .done
    add eax, eax
.done:
    mov dword [DMA_ERROR], ecx
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
