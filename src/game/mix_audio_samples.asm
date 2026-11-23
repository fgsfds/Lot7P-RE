bits 32

; Mix four unsigned sample channels through their volume tables and clamp each output byte.
; EAX: destination, EDX: sample count. Active positions are nonnegative signed fixed-point values.
; Consume each channel step, sum its volume lookup, and clamp the output to 0..255.
mix_audio_samples:
    push ebx
    push ecx
    push esi
    push edi
    sub esp, 4
    push edx
    mov edi, eax
    xor edx, edx
    mov dword [esp + 4], edx
    jmp near .check_sample_count
.output_sample:
    mov ecx, 0x80
    xor edx, edx
.mix_channel:
    mov eax, edx
    shl eax, 2
    mov esi, dword [eax + CHANNEL_POSITIONS]
    test esi, esi
    jl short .next_channel
    mov ebx, esi
    sar ebx, 0xc
    mov esi, dword [eax + CHANNEL_ENDS]
    sub esi, ebx
    mov ebx, dword [AUDIO_SAMPLE_CACHE]
    add ebx, esi
    mov bl, byte [ebx]
    and ebx, strict dword 0xff
    mov esi, edx
    shl esi, 0xa
    add ecx, dword [esi + ebx*4 + CHANNEL_VOLUME_TABLES]
    mov ebx, dword [eax + CHANNEL_STEPS]
    sub dword [eax + CHANNEL_POSITIONS], ebx
.next_channel:
    inc edx
    cmp edx, 4
    jl short .mix_channel
    test ecx, ecx
    jge short .clamp_high
    xor ecx, ecx
    jmp short .store_sample
.clamp_high:
    cmp ecx, strict dword 0xff
    jle short .store_sample
    mov ecx, 0xff
.store_sample:
    mov byte [edi], cl
    inc edi
    inc dword [esp + 4]
.check_sample_count:
    mov eax, dword [esp + 4]
    cmp eax, dword [esp]
    jl short .output_sample
    add esp, 8
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret
