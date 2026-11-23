bits 32

; Program DMA channel one and submit a single-cycle DSP playback command.
; EAX: linear buffer, EDX: byte count. Preserve the original count-minus-one DMA/DSP encoding.
program_audio_dma:
    push ebx
    push ecx
    push esi
    mov ecx, eax
    mov ebx, edx
    mov edx, 0xa
    mov eax, 5
    out dx, al
    mov edx, 0xc
    xor eax, eax
    out dx, al
    mov edx, 0xb
    mov eax, 0x49
    out dx, al
    mov eax, ecx
    and eax, 0xff
    mov edx, 2
    out dx, al
    mov eax, ecx
    sar eax, 8
    and eax, 0xff
    mov edx, 2
    out dx, al
    dec ebx
    mov esi, ebx
    and esi, strict dword 0xff
    mov edx, 3
    mov eax, esi
    out dx, al
    sar ebx, 8
    and ebx, strict dword 0xff
    mov edx, 3
    mov eax, ebx
    out dx, al
    mov eax, ecx
    sar eax, 0x10
    and eax, 0xff
    mov edx, 0x83
    out dx, al
    mov edx, 0xa
    mov eax, 1
    out dx, al
    mov eax, 0x14
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_play_command:
    in al, dx
    test al, 0x80
    jne short .wait_play_command
    mov al, ah
    out dx, al
    mov eax, esi
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_count_low:
    in al, dx
    test al, 0x80
    jne short .wait_count_low
    mov al, ah
    out dx, al
    mov eax, ebx
    mov ah, al
    mov dx, word [DSP_BASE_PORT]
    add dx, 0xc
.wait_count_high:
    in al, dx
    test al, 0x80
    jne short .wait_count_high
    mov al, ah
    out dx, al
    pop esi
    pop ecx
    pop ebx
    ret
