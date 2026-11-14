bits 32

; Interrupt-driven music event dispatch and voice handling.
    lea eax, [byte eax + 0]

event_dispatch_table:
    dd FIRST_EVENT_CASE, FIRST_EVENT_CASE + 0x14
    dd FIRST_EVENT_CASE + 0x28, FIRST_EVENT_CASE + 0x3c, FIRST_EVENT_CASE + 0x47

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
    mov eax, [MUSIC_TICK]
    cmp eax, [NEXT_EVENT_TICK]
    jl near FLUSH_OUTPUT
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
    jnl near ADVANCE_EVENT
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
    jmp near ADVANCE_EVENT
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
    jng near ADVANCE_EVENT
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
    jmp near ADVANCE_EVENT
.higher_channels:
