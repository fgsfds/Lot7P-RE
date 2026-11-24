bits 32

; Select DMA error messages through the relocated dispatch table, retaining its cached-error entry.
dma_error_message:
    dd CODE_BASE + .cached_error
    dd CODE_BASE + .success
    dd CODE_BASE + .invalid_channel
    dd CODE_BASE + .reserved_channel
.lookup:
    inc eax
    cmp eax, 3
    ja short .unknown_error
    jmp dword cs:[eax*4 + DMA_ERROR_DISPATCH]
.cached_error:
    mov eax, dword [DMA_ERROR]
    inc eax
    cmp eax, 3
    ja short .unknown_error
    jmp dword cs:[eax*4 + DMA_ERROR_DISPATCH]
.success:
    mov eax, DMA_OK_MESSAGE
    ret
.invalid_channel:
    mov eax, DMA_INVALID_CHANNEL_MESSAGE
    ret
.reserved_channel:
    mov eax, DMA_RESERVED_CHANNEL_MESSAGE
    ret
.unknown_error:
    mov eax, DMA_UNKNOWN_ERROR_MESSAGE
    ret
    lea eax, [byte eax + 0]
