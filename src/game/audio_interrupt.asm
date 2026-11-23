bits 32

; Advance DMA segments, alternate audio buffers, and mix the next buffer.
; Interrupt entry saves general registers and DS/ES/FS/GS, clears DF, and restores DS.
; Its final jump reaches the shared PIC acknowledgement and IRETD tail.
audio_interrupt:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call LOAD_DATA_SELECTOR
    mov eax, dword [AUDIO_DMA_CURSOR]
    add eax, 0x10000
    xor ax, ax
    mov dword [AUDIO_DMA_CURSOR], eax
    mov eax, dword [AUDIO_DMA_CURSOR]
    cmp eax, dword [AUDIO_DMA_END]
    jge short .next_buffer
    mov edx, dword [AUDIO_DMA_CURSOR]
    xor dx, dx
    mov eax, dword [AUDIO_DMA_END]
    xor ax, ax
    cmp edx, eax
    jne short .full_segment
    mov edx, dword [AUDIO_DMA_END]
    sub edx, dword [AUDIO_DMA_CURSOR]
    mov eax, dword [AUDIO_DMA_CURSOR]
.program_segment:
    call PROGRAM_AUDIO_DMA
    jmp short .acknowledge_dsp
.full_segment:
    mov eax, dword [AUDIO_DMA_CURSOR]
    mov edx, 0x10000
    jmp short .program_segment
.next_buffer:
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    mov edx, 0x100
    call BEGIN_AUDIO_DMA
    mov eax, dword [AUDIO_BUFFER_XOR]
    xor dword [AUDIO_CURRENT_BUFFER], eax
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    mov edx, 0x100
    call MIX_AUDIO_SAMPLES
.acknowledge_dsp:
    xor eax, eax
    mov ax, word [DSP_BASE_PORT]
    add eax, 0xe
    call READ_PORT_BYTE
    jmp near ACKNOWLEDGE_AUDIO_INTERRUPT
