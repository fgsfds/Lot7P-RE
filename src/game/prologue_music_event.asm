bits 32

; Interrupt-driven music event dispatch and note release.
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
