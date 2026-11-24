bits 32

; Validate EAX DMA channel and record invalid or reserved channel errors.
dma_validate_channel:
    push ebx
    push edx
    xor edx, edx
    xor ebx, ebx
    test eax, eax
    jl short .invalid_channel
    cmp eax, 7
    jle short .check_availability
.invalid_channel:
    mov ebx, 1
    jmp short .failed
.check_availability:
    shl eax, 5
    cmp dword [eax + DMA_CHANNELS], 0
    jne short .done
    mov ebx, 2
.failed:
    mov edx, 0xffffffff
.done:
    mov dword [DMA_ERROR], ebx
    mov eax, edx
    pop edx
    pop ebx
    ret
    nop
