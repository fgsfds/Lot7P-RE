bits 32

; Allocate sample buffers, reset the DSP, install its interrupt vector, and start DMA.
; Return EAX: zero when disabled or configured, -1 on allocation failure.
; The reset-response flag is overwritten by the next DSP command, as in the original.
; REP STOSD retains the original ES and direction-flag assumptions.
initialize_audio:
    push ebx
    push ecx
    push edx
    push edi
    cmp byte [AUDIO_DEVICE], 0
    je near .return
    cmp word [AUDIO_DOS_SEGMENT], -1
    jne short .allocate_cache
    mov ebx, 0x20
    mov ax, 0x100
    int 0x31
    jae short .save_dos_allocation
    mov ax, 0xffff
.save_dos_allocation:
    mov word [AUDIO_DOS_SELECTOR], dx
    mov word [AUDIO_DOS_SEGMENT], ax
    cmp ax, strict word 0xffff
    jne short .dos_buffer_ready
.failed:
    mov eax, 0xffffffff
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
.dos_buffer_ready:
    and eax, 0xffff
    shl eax, 4
    mov dword [AUDIO_DMA_BASE], eax
.allocate_cache:
    mov eax, 0x20000
    call ALLOCATE_MEMORY
    mov edi, eax
    mov dword [AUDIO_SAMPLE_CACHE], eax
    test eax, eax
    je short .failed
    mov ecx, 0x8000
    mov eax, 0x80808080
    rep stosd
    xor eax, eax
    mov al, byte [AUDIO_DEVICE]
    dec eax
    shl eax, 4
    mov edx, 0x220
    add edx, eax
    mov word [DSP_BASE_PORT], dx
    mov al, 1
    mov dx, word [DSP_BASE_PORT]
    add dx, 6
    out dx, al
    in al, dx
    in al, dx
    in al, dx
    in al, dx
    xor al, al
    out dx, al
    add dx, 4
    mov cx, 0x64
.wait_reset_response:
    in al, dx
    cmp al, 0xaa
    je short .reset_response_received
    loop .wait_reset_response
    mov ax, 1
    jmp near .enable_speaker
.reset_response_received:
    xor ax, ax
.enable_speaker:
    mov eax, 0xd1
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_speaker_command:
    in al, dx
    test al, 0x80
    jne short .wait_speaker_command
    mov al, ah
    out dx, al
    mov eax, 0x40
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_rate_command:
    in al, dx
    test al, 0x80
    jne short .wait_rate_command
    mov al, ah
    out dx, al
    mov eax, 0xa6
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_time_constant:
    in al, dx
    test al, 0x80
    jne short .wait_time_constant
    mov al, ah
    out dx, al
    mov edx, 0x21
    in al, dx
    mov word [SAVED_PIC_MASK], ax
    xor ah, ah
    and al, 0x7f
    and eax, 0xffff
    mov edx, 0x21
    out dx, al
    mov eax, 0xf
    call GET_INTERRUPT_VECTOR
    mov word [SAVED_AUDIO_VECTOR_SELECTOR], dx
    mov dword [SAVED_AUDIO_VECTOR_OFFSET], eax
    call DISABLE_INTERRUPTS
    mov eax, 0xf
    mov ecx, cs
    mov ebx, AUDIO_INTERRUPT_ENTRY
    call SET_INTERRUPT_VECTOR
    call ENABLE_INTERRUPTS
    xor edx, edx
    mov ebx, 0xffffffff
.clear_channels:
    mov dword [edx*4 + CHANNEL_POSITIONS], ebx
    xor ecx, ecx
    mov dword [edx*4 + CHANNEL_STEPS], ecx
    mov dword [edx*4 + CHANNEL_ENDS], ecx
    inc edx
    cmp edx, 4
    jl short .clear_channels
    mov eax, dword [AUDIO_DMA_BASE]
    mov dword [AUDIO_CURRENT_BUFFER], eax
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    add eax, 0x100
    mov edx, dword [AUDIO_CURRENT_BUFFER]
    xor eax, edx
    mov dword [AUDIO_BUFFER_XOR], eax
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    mov edx, 0x100
    call MIX_AUDIO_SAMPLES
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    mov edx, 0x100
    call BEGIN_AUDIO_DMA
    mov eax, dword [AUDIO_BUFFER_XOR]
    xor dword [AUDIO_CURRENT_BUFFER], eax
    mov eax, dword [AUDIO_CURRENT_BUFFER]
    mov edx, 0x100
    call MIX_AUDIO_SAMPLES
.return:
    xor eax, eax
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
