bits 32

; Limit an audio transfer to the next 64-KiB boundary and program its first segment.
; EAX: linear buffer, EDX: byte count. Save the end address and submit the first bounded transfer.
begin_audio_dma:
    mov dword [AUDIO_DMA_CURSOR], eax
    mov eax, dword [AUDIO_DMA_CURSOR]
    add edx, eax
    mov dword [AUDIO_DMA_END], edx
    mov edx, dword [AUDIO_DMA_CURSOR]
    xor dx, dx
    mov eax, dword [AUDIO_DMA_END]
    xor ax, ax
    cmp edx, eax
    jne short .limit_to_boundary
    mov eax, dword [AUDIO_DMA_END]
    mov edx, dword [AUDIO_DMA_CURSOR]
    jmp short .transfer_length
.limit_to_boundary:
    mov edx, dword [AUDIO_DMA_CURSOR]
    and edx, strict dword 0xffff
    mov eax, 0x10000
.transfer_length:
    sub eax, edx
    mov edx, eax
    mov eax, dword [AUDIO_DMA_CURSOR]
