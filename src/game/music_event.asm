bits 32

; Interrupt-driven music event dispatch and voice handling.
    lea eax, [byte eax + 0]

event_dispatch_table:
    dd CODE_BASE + music_event_interrupt.bass_drum - $$
    dd CODE_BASE + music_event_interrupt.snare_drum - $$
    dd CODE_BASE + music_event_interrupt.tom_tom - $$
    dd CODE_BASE + music_event_interrupt.cymbal - $$
    dd CODE_BASE + music_event_interrupt.hi_hat - $$

music_event_interrupt:
    pushad
    push ds
    push es
    push fs
    push gs
    mov ebp, esp
    cld
    call ENTER_INTERRUPT
    mov edx, [MUSIC_TICK]
    add edx, 0x2
    mov [MUSIC_TICK], edx
    cmp edx, [NEXT_EVENT_TICK]
    jl near ACKNOWLEDGE_TIMER
    xor edx, edx
    mov [OUTPUT_COUNT], dx
.check_event_time:
    mov eax, [MUSIC_TICK]
    cmp eax, [NEXT_EVENT_TICK]
    jl near .flush_output
    movsx eax, word [EVENT_INDEX]
    mov eax, [eax * 4 + EVENT_TABLE]
    mov [CURRENT_EVENT], eax
    sar eax, byte 0x8
    and eax, 0xf
    mov [EVENT_CHANNEL], ax
    test byte [CURRENT_EVENT], 0xc0
    jnz near .other_event
    xor edi, edi
    mov [VOICE_INDEX], di
.find_voice:
    movsx eax, word [VOICE_INDEX]
    xor edx, edx
    mov dl, [eax + VOICE_NOTE]
    mov ebx, [CURRENT_EVENT]
    and ebx, 0x3f
    cmp edx, ebx
    jnz short .next_voice
    mov al, [eax + VOICE_CHANNEL]
    and eax, 0xff
    mov edx, [CURRENT_EVENT]
    sar edx, byte 0x8
    and edx, 0xf
    cmp eax, edx
    jz short .check_voice_match
.next_voice:
    mov ax, [VOICE_INDEX]
    cmp ax, [VOICE_COUNT]
    jnl short .check_voice_match
    inc eax
    mov [VOICE_INDEX], ax
    jmp short .find_voice
.check_voice_match:
    mov ax, [VOICE_INDEX]
    cmp ax, [VOICE_COUNT]
    jnl near .advance_event
    movsx eax, word [OUTPUT_COUNT]
    xor dl, dl
    mov [eax + OUTPUT_VALUES], dl
    mov cx, [OUTPUT_COUNT]
    inc ecx
    mov [OUTPUT_COUNT], cx
    mov dl, [VOICE_INDEX]
    add dl, 0xb0
    movsx eax, cx
    mov [eax + OUTPUT_VALUES], dl
    mov eax, [CURRENT_EVENT]
    and eax, 0x3f
    movsx eax, word [nosplit eax * 2 + NOTE_FREQUENCIES]
    sar eax, byte 0x8
    and eax, 0xdf
    mov dl, al
    mov esi, ecx
    inc esi
    mov [OUTPUT_COUNT], si
    movsx eax, si
    mov [eax + OUTPUT_VALUES], dl
    movsx eax, word [VOICE_INDEX]
    xor dh, dh
    mov [eax + VOICE_NOTE], dh
    xor ecx, ecx
    mov [eax * 4 + VOICE_STATE], ecx
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    jmp near .advance_event
.other_event:
    movsx eax, word [EVENT_CHANNEL]
    mov al, [eax + CHANNEL_LEVELS]
    xor ah, ah
    mov [EVENT_LEVEL], ax
    mov eax, [CURRENT_EVENT]
    and eax, strict dword 0xc0
    cmp eax, strict dword 0x80
    jnz short .check_level_increase
    mov cx, [EVENT_LEVEL]
    sub ecx, 0x4
    mov [EVENT_LEVEL], cx
    test cx, cx
    jnl short .check_level_increase
    xor edi, edi
    mov [EVENT_LEVEL], di
.check_level_increase:
    mov eax, [CURRENT_EVENT]
    and eax, strict dword 0xc0
    cmp eax, strict dword 0xc0
    jnz short .select_channel_voice
    mov ax, [EVENT_LEVEL]
    add eax, strict dword 0x4
    mov [EVENT_LEVEL], ax
    cmp ax, strict word 0x3f
    jng short .select_channel_voice
    mov word [EVENT_LEVEL], 0x3f
.select_channel_voice:
    mov cx, [EVENT_CHANNEL]
    cmp cx, 0xb
    jnl near .higher_channels
    xor esi, esi
    mov [OLDEST_VOICE_AGE], esi
    mov ax, [VOICE_COUNT]
    mov [VOICE_INDEX], ax
    xor esi, esi
    mov [CANDIDATE_VOICE], si
    mov cx, [VOICE_COUNT]
    jmp short .check_candidate
.test_candidate:
    cwde
    mov edx, [NEXT_EVENT_TICK]
    sub edx, [eax * 4 + VOICE_STATE]
    cmp edx, [OLDEST_VOICE_AGE]
    jl short .next_candidate
    mov al, [eax + VOICE_CHANNEL]
    xor ah, ah
    cmp ax, [EVENT_CHANNEL]
    jnz short .next_candidate
    mov [OLDEST_VOICE_AGE], edx
    mov ax, [CANDIDATE_VOICE]
    mov [VOICE_INDEX], ax
.next_candidate:
    inc word [CANDIDATE_VOICE]
.check_candidate:
    mov ax, [CANDIDATE_VOICE]
    cmp ax, cx
    jl short .test_candidate
    cmp cx, [VOICE_INDEX]
    jng near .advance_event
    movsx eax, word [OUTPUT_COUNT]
    xor bh, bh
    mov [eax + OUTPUT_VALUES], bh
    mov di, [OUTPUT_COUNT]
    inc edi
    mov [OUTPUT_COUNT], di
    mov cl, [VOICE_INDEX]
    add cl, 0xb0
    movsx eax, di
    mov [eax + OUTPUT_VALUES], cl
    mov eax, edi
    inc eax
    mov [OUTPUT_COUNT], ax
    cwde
    mov [eax + OUTPUT_VALUES], bh
    movsx eax, word [EVENT_CHANNEL]
    mov al, [eax + CHANNEL_INSTRUMENTS]
    and eax, strict dword 0xff
    imul eax, eax, 0xb
    mov al, [eax + INSTRUMENT_LEVEL]
    and al, 0xc0
    xor edx, edx
    mov dl, al
    mov ax, [EVENT_LEVEL]
    xor al, 0x3f
    mov bx, [OUTPUT_COUNT]
    inc ebx
    mov [OUTPUT_COUNT], bx
    add edx, eax
    mov [OUTPUT_LEVEL], dx
    movsx eax, bx
    xor dl, dl
    mov [eax + OUTPUT_VALUES], dl
    movsx eax, word [VOICE_INDEX]
    mov esi, ebx
    inc esi
    mov [OUTPUT_COUNT], si
    mov bl, [eax + OPERATOR_OFFSETS]
    add bl, 0x43
    movsx edx, si
    mov [edx + OUTPUT_VALUES], bl
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    movsx edx, di
    mov bl, [OUTPUT_LEVEL]
    mov [edx + OUTPUT_VALUES], bl
    mov edx, edi
    inc edx
    mov [OUTPUT_COUNT], dx
    movsx edx, dx
    xor bl, bl
    mov [edx + OUTPUT_VALUES], bl
    inc word [OUTPUT_COUNT]
    mov bl, [VOICE_INDEX]
    add bl, 0xa0
    movsx edx, word [OUTPUT_COUNT]
    mov [edx + OUTPUT_VALUES], bl
    mov edx, [CURRENT_EVENT]
    and edx, 0x3f
    mov ch, [nosplit edx * 2 + NOTE_FREQUENCIES]
    mov si, [OUTPUT_COUNT]
    inc esi
    mov [OUTPUT_COUNT], si
    movsx ebx, si
    mov [ebx + OUTPUT_VALUES], ch
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    movsx ebx, di
    xor ch, ch
    mov [ebx + OUTPUT_VALUES], ch
    mov ebx, edi
    inc ebx
    mov [OUTPUT_COUNT], bx
    movsx ebx, bx
    mov [ebx + OUTPUT_VALUES], cl
    movsx edx, word [nosplit edx * 2 + NOTE_FREQUENCIES]
    sar edx, byte 0x8
    mov bl, dl
    or bl, 0x20
    mov cx, [OUTPUT_COUNT]
    inc ecx
    mov [OUTPUT_COUNT], cx
    movsx edx, cx
    mov [edx + OUTPUT_VALUES], bl
    mov dl, [CURRENT_EVENT]
    and dl, 0x3f
    mov [eax + VOICE_NOTE], dl
    mov edx, [NEXT_EVENT_TICK]
    mov [eax * 4 + VOICE_STATE], edx
    mov esi, ecx
    inc esi
    mov [OUTPUT_COUNT], si
    jmp near .advance_event
.higher_channels:
    mov ax, [RHYTHM_CONTROL]
    xor ah, ah
    and al, 0x20
    test ax, ax
    jng near .advance_event
    mov eax, [CURRENT_EVENT]
    and eax, 0x3f
    mov ax, [nosplit eax * 2 + NOTE_FREQUENCIES]
    mov [DRUM_FREQUENCY], ax
    mov ax, cx
    sub ax, 0xb
    cmp ax, strict word 0x4
    ja near .queue_drum_frequency
    and eax, strict dword 0xffff
    mov dx, [DRUM_FREQUENCY]
    sub edx, 0x800
    ; Dispatch channels 11 through 15 through the adjacent code table.
    jmp dword near [cs:eax * 4 + CODE_BASE + event_dispatch_table - $$]
.bass_drum:
    mov word [DRUM_MASK], 0x10
    mov word [DRUM_VOICE], 0x6
    jmp short .set_drum_frequency
.snare_drum:
    mov word [DRUM_MASK], 0x8
    mov word [DRUM_VOICE], 0x7
    jmp short .set_drum_frequency
.tom_tom:
    mov word [DRUM_MASK], 0x4
.use_voice_eight:
    mov word [DRUM_VOICE], 0x8
    jmp short .queue_drum_frequency
.cymbal:
    mov word [DRUM_MASK], 0x2
    jmp short .use_voice_eight
.hi_hat:
    mov word [DRUM_MASK], 0x1
    mov word [DRUM_VOICE], 0x7
.set_drum_frequency:
    mov [DRUM_FREQUENCY], dx
.queue_drum_frequency:
    ; Queue the frequency and clear the drum bit before retriggering it.
    movsx eax, word [OUTPUT_COUNT]
    xor dl, dl
    mov [eax + OUTPUT_VALUES], dl
    mov cx, [OUTPUT_COUNT]
    inc ecx
    mov [OUTPUT_COUNT], cx
    mov dl, [DRUM_VOICE]
    add dl, 0xa0
    movsx eax, cx
    mov [eax + OUTPUT_VALUES], dl
    mov dl, [DRUM_FREQUENCY]
    mov esi, ecx
    inc esi
    mov [OUTPUT_COUNT], si
    movsx eax, si
    mov [eax + OUTPUT_VALUES], dl
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    movsx eax, di
    xor dh, dh
    mov [eax + OUTPUT_VALUES], dh
    mov eax, edi
    inc eax
    mov [OUTPUT_COUNT], ax
    mov dl, [DRUM_VOICE]
    add dl, 0xb0
    cwde
    mov [eax + OUTPUT_VALUES], dl
    movsx eax, word [DRUM_FREQUENCY]
    sar eax, byte 0x8
    and eax, strict dword 0xdf
    mov dl, al
    mov bx, [OUTPUT_COUNT]
    inc ebx
    mov [OUTPUT_COUNT], bx
    movsx eax, bx
    mov [eax + OUTPUT_VALUES], dl
    mov ecx, ebx
    inc ecx
    mov [OUTPUT_COUNT], cx
    movsx eax, cx
    mov [eax + OUTPUT_VALUES], dh
    mov esi, ecx
    inc esi
    mov [OUTPUT_COUNT], si
    movsx eax, si
    mov byte [eax + OUTPUT_VALUES], 0xbd
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    mov al, 0xff
    sub al, [DRUM_MASK]
    mov dl, [RHYTHM_CONTROL]
    and dl, al
    movsx eax, di
    mov [eax + OUTPUT_VALUES], dl
    mov ax, [DRUM_MASK]
    or [RHYTHM_CONTROL], ax
    mov ebx, edi
    inc ebx
    mov [OUTPUT_COUNT], bx
    mov cx, [EVENT_CHANNEL]
    cmp cx, 0xb
    jz short .set_carrier_level
    cmp cx, 0xc
    jz short .set_carrier_level
    cmp cx, 0xe
    jnz near .set_modulator_level
.set_carrier_level:
    movsx eax, word [EVENT_CHANNEL]
    mov al, [eax + CHANNEL_INSTRUMENTS]
    and eax, strict dword 0xff
    imul eax, eax, 0xb
    mov al, [eax + INSTRUMENT_LEVEL]
    and al, 0xc0
    xor ah, ah
    mov dx, [EVENT_LEVEL]
    xor dl, 0x3f
    add eax, edx
    mov [OUTPUT_LEVEL], ax
    movsx eax, word [OUTPUT_COUNT]
    xor dl, dl
    mov [eax + OUTPUT_VALUES], dl
    movsx eax, word [DRUM_VOICE]
    mov si, [OUTPUT_COUNT]
    inc esi
    mov [OUTPUT_COUNT], si
    mov dl, [eax + OPERATOR_OFFSETS]
    add dl, 0x43
    movsx eax, si
    mov [eax + OUTPUT_VALUES], dl
    mov edi, esi
    inc edi
    mov [OUTPUT_COUNT], di
    movsx eax, di
    mov dl, [OUTPUT_LEVEL]
    mov [eax + OUTPUT_VALUES], dl
    mov eax, edi
    inc eax
    mov [OUTPUT_COUNT], ax
    jmp near .retrigger_drum
.set_modulator_level:
    movsx eax, cx
    mov al, [eax + CHANNEL_INSTRUMENTS]
    and eax, strict dword 0xff
    imul eax, eax, 0xb
    mov al, [eax + INSTRUMENT_MODULATOR_LEVEL]
    and al, 0xc0
    xor edx, edx
    mov dl, al
    mov ax, [EVENT_LEVEL]
    xor al, 0x3f
    add edx, eax
    mov [OUTPUT_LEVEL], dx
    movsx eax, bx
    xor ch, ch
    mov [eax + OUTPUT_VALUES], ch
    movsx eax, word [DRUM_VOICE]
    mov edx, ebx
    inc edx
    mov [OUTPUT_COUNT], dx
    mov dl, [eax + OPERATOR_OFFSETS]
    add dl, 0x40
    movsx eax, word [OUTPUT_COUNT]
    mov [eax + OUTPUT_VALUES], dl
    mov bx, [OUTPUT_COUNT]
    inc ebx
    mov [OUTPUT_COUNT], bx
    movsx eax, bx
    mov dl, [OUTPUT_LEVEL]
    mov [eax + OUTPUT_VALUES], dl
    mov ecx, ebx
    inc ecx
    mov [OUTPUT_COUNT], cx
.retrigger_drum:
    movsx eax, word [OUTPUT_COUNT]
    xor dh, dh
    mov [eax + OUTPUT_VALUES], dh
    mov dx, [OUTPUT_COUNT]
    inc edx
    mov [OUTPUT_COUNT], dx
    movsx eax, dx
    mov byte [eax + OUTPUT_VALUES], 0xbd
    mov ebx, edx
    inc ebx
    mov [OUTPUT_COUNT], bx
    movsx eax, bx
    mov dl, [RHYTHM_CONTROL]
    mov [eax + OUTPUT_VALUES], dl
    mov ecx, ebx
    inc ecx
    mov [OUTPUT_COUNT], cx
.advance_event:
    mov dx, [EVENT_INDEX]
    inc edx
    mov [EVENT_INDEX], dx
    cmp dx, [EVENT_COUNT]
    jl short .read_next_event
    xor ecx, ecx
    mov [EVENT_INDEX], cx
.read_next_event:
    ; Read the next event and round its tick to the channel's timing quantum.
    movsx eax, word [EVENT_INDEX]
    mov eax, [eax * 4 + EVENT_TABLE]
    mov [CURRENT_EVENT], eax
    cmp word [EVENT_INDEX], 0x0
    jnz short .schedule_event
    sar eax, byte 0xc
    dec eax
    mov [MUSIC_TICK], eax
.schedule_event:
    mov eax, [CURRENT_EVENT]
    sar eax, byte 0x8
    and eax, 0xf
    xor ebx, ebx
    mov bl, [eax + CHANNEL_TIMING_DIVISORS]
    mov eax, 0xf0
    mov edx, eax
    sar edx, byte 0x1f
    idiv ebx
    mov [EVENT_QUANTUM], ax
    movsx ebx, ax
    mov edx, ebx
    sar edx, 1
    mov eax, [CURRENT_EVENT]
    sar eax, byte 0xc
    add edx, eax
    mov eax, edx
    sar edx, byte 0x1f
    idiv ebx
    imul eax, ebx
    mov [NEXT_EVENT_TICK], eax
    jmp near .check_event_time
.flush_output:
    xor ebx, ebx
    mov [VOICE_INDEX], bx
    jmp short .check_output
.write_output:
    ; Each output entry holds the OPL bank, register, and value.
    cwde
    xor ecx, ecx
    mov cl, [eax + OUTPUT_DATA]
    xor ebx, ebx
    mov bl, [eax + OUTPUT_REGISTER]
    mov al, [eax + OUTPUT_VALUES]
    and eax, strict dword 0xff
    mov dx, 0x388
    add dl, al
    add dl, al
    mov al, bl
    out dx, al
    times 5 in al, dx
    inc dx
    mov al, cl
    out dx, al
    mov ecx, 0x21
.wait_after_data:
    in al, dx
    loop .wait_after_data
    add word [VOICE_INDEX], 0x3
.check_output:
    mov ax, [VOICE_INDEX]
    cmp ax, [OUTPUT_COUNT]
    jl short .write_output
    jmp near ACKNOWLEDGE_TIMER
