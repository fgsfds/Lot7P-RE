bits 32

; Find or replace a sample-cache slot and configure one of four mixing channels.
; EAX: sample filename, EDX: fixed-point step, EBX: volume.
; Preserve prefix-name comparisons, the original cache-selection flow, and early shared returns.
; Volume tables use signed samples centered at 80h; positions use twelve fractional bits.
start_sample_channel:
    push ecx
    push esi
    push edi
    push ebp
    sub esp, 0x14
    mov ebp, eax
    mov dword [esp], edx
    mov dword [esp + 8], ebx
    cmp byte [AUDIO_DEVICE], 0
    je near CHANNEL_RETURN
    test ebx, ebx
    jle near CHANNEL_RETURN
    mov eax, ebp
    call STRING_LENGTH
    mov dword [esp + 0x10], eax
    mov dword [esp + 0xc], 0xffffffff
    xor edx, edx
.find_cached_sample:
    cmp dword [edx*4 + CHANNEL_POSITIONS], 0
    jge short .next_cached_slot
    xor edi, edi
    xor eax, eax
    jmp short .check_cached_name_length
.compare_cached_name:
    imul esi, edx, 0xd
    mov cl, byte [esi + eax + CHANNEL_NAMES]
    cmp cl, byte [eax + ebp]
    jne short .next_cached_slot
    inc eax
.check_cached_name_length:
    cmp eax, dword [esp + 0x10]
    jl short .compare_cached_name
    test edi, edi
    jne short .next_cached_slot
    mov dword [esp + 0xc], edx
.next_cached_slot:
    inc edx
    cmp edx, 4
    jl short .find_cached_sample
    cmp dword [esp + 0xc], -1
    jne near .configure_channel
    xor eax, eax
    mov dword [esp + 0xc], eax
    mov edx, 1
.select_victim:
    mov eax, dword [esp + 0xc]
    mov ebx, dword [edx*4 + CHANNEL_POSITIONS]
    cmp ebx, dword [eax*4 + CHANNEL_POSITIONS]
    jge short .next_victim
    mov dword [esp + 0xc], edx
.next_victim:
    inc edx
    cmp edx, 4
    jl short .select_victim
    xor esi, esi
    mov dword [esp + 4], esi
    xor edx, edx
.find_duplicate:
    cmp edx, dword [esp + 0xc]
    je short .next_duplicate
    xor edi, edi
    xor eax, eax
    jmp short .check_duplicate_name_length
.compare_duplicate_name:
    imul esi, edx, 0xd
    mov cl, byte [esi + eax + CHANNEL_NAMES]
    cmp cl, byte [eax + ebp]
    jne short .next_duplicate
    inc eax
.check_duplicate_name_length:
    cmp eax, dword [esp + 0x10]
    jl short .compare_duplicate_name
    test edi, edi
    jne short .next_duplicate
    mov edi, dword [esp + 0xc]
    shl edi, 0xf
    mov eax, dword [AUDIO_SAMPLE_CACHE]
    add edi, eax
    mov esi, edx
    shl esi, 0xf
    add esi, eax
    mov ecx, 0x2000
    rep movsd
    mov eax, dword [esp + 0xc]
    mov edx, dword [edx*4 + CHANNEL_LENGTHS]
    mov dword [eax*4 + CHANNEL_LENGTHS], edx
    jmp short .prepare_name_copy
.next_duplicate:
    inc edx
    cmp edx, 4
    jl short .find_duplicate
    cmp dword [esp + 4], 0
    jne short .prepare_name_copy
    mov edx, dword [esp + 0xc]
    shl edx, 0xf
    mov eax, ebp
    call LOAD_SAMPLE_FILE
    mov edx, dword [esp + 0xc]
    mov dword [edx*4 + CHANNEL_LENGTHS], eax
.prepare_name_copy:
    xor eax, eax
    mov edi, dword [esp + 0xc]
    mov esi, dword [esp + 0x10]
    jmp short .check_name_length
.copy_name:
    imul edx, edi, 0xd
    mov bl, byte [eax + ebp]
    mov byte [edx + eax + CHANNEL_NAMES], bl
    inc eax
.check_name_length:
    cmp eax, esi
    jl short .copy_name
.configure_channel:
    mov eax, dword [esp + 0xc]
    mov dword [eax*4 + CHANNEL_POSITIONS], 0xffffffff
    cmp dword [esp + 8], strict dword 0xff
    jl short .scaled_volume
    xor edx, edx
.full_volume_entry:
    mov ebx, dword [esp + 0xc]
    shl ebx, 0xa
    mov eax, edx
    shl eax, 2
    add eax, ebx
    lea ebx, [edx - 0x80]
    mov dword [eax + CHANNEL_VOLUME_TABLES], ebx
    inc edx
    cmp edx, strict dword 0x100
    jl short .full_volume_entry
    jmp short .arm_channel
.scaled_volume:
    xor edx, edx
.scaled_volume_entry:
    lea eax, [edx - 0x80]
    mov ebx, dword [esp + 8]
    imul ebx, eax
    sar ebx, 8
    mov esi, dword [esp + 0xc]
    shl esi, 0xa
    mov eax, edx
    mov dword [esi + eax*4 + CHANNEL_VOLUME_TABLES], ebx
    inc edx
    cmp edx, strict dword 0x100
    jl short .scaled_volume_entry
.arm_channel:
    mov eax, dword [esp + 0xc]
    mov edx, dword [esp]
    mov dword [eax*4 + CHANNEL_STEPS], edx
    mov edx, eax
    shl edx, 0xf
    mov ecx, dword [eax*4 + CHANNEL_LENGTHS]
    add edx, ecx
    dec edx
    mov dword [eax*4 + CHANNEL_ENDS], edx
    lea edx, [ecx - 1]
    shl edx, 0xc
    mov dword [eax*4 + CHANNEL_POSITIONS], edx
    jmp near CHANNEL_RETURN
