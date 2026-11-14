bits 32

; AL selects the OPL bank, BL holds the register, and CL holds its value.
%macro write_opl 0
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
%%wait_after_data:
    in al, dx
    loop %%wait_after_data
%endmacro

; Push instrument bytes 10 through 2 in reverse argument order.
; Each push moves the remaining record one dword farther from ESP.
%macro push_instrument_parameters 1
    %assign stack_argument %1 + 10
    %rep 9
        xor eax, eax
        mov al, [esp + stack_argument]
        push eax
        %assign stack_argument stack_argument + 3
    %endrep
%endmacro

; Load KSM music, initialize instruments, and start or stop playback.
load_song:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    sub esp, 0x10c
    mov edi, eax
    cmp byte [MUSIC_ENABLED], 0x0
    jz near .done
    cmp word [INSTRUMENTS_PENDING], 0x1
    jnz near .check_filename
    push dword 0x100
    push dword 0x200
    push dword INSTRUMENT_FILE
    call OPEN_FILE
    add esp, 0xc
    mov esi, eax
    cmp eax, -1
    jnz short .load_instrument_table
    push dword INSTRUMENT_FILE_ERROR
    jmp near REPORT_INSTRUMENT_ERROR
.load_instrument_table:
    ; Each instrument record is 33 bytes. The OPL parameters start at byte 20.
    xor ecx, ecx
.read_instrument:
    mov eax, esi
    mov edx, esp
    mov ebx, 0x21
    call READ_FILE
    xor eax, eax
.copy_instrument:
    imul edx, ecx, 0xb
    mov bl, [esp + eax + 0x14]
    mov [edx + eax + INSTRUMENT_TABLE], bl
    inc eax
    cmp eax, 0xb
    jl short .copy_instrument
    inc ecx
    cmp ecx, 0x100
    jl short .read_instrument
    mov eax, esi
    call CLOSE_FILE
    mov word [VOICE_COUNT], 0x9
    xor eax, eax
    mov ebx, 0x1
    mov ecx, 0x20
    write_opl
    xor eax, eax
    mov ebx, 0x4
    xor ecx, ecx
    write_opl
    xor eax, eax
    mov ebx, 0x8
    xor ecx, ecx
    write_opl
    xor ecx, ecx
    mov [INSTRUMENTS_PENDING], cx
.check_filename:
    mov eax, edi
    mov edx, UPPERCASE_EXTENSION
    call FIND_SUBSTRING
    test eax, eax
    jnz short .open_song
    mov eax, edi
    mov edx, LOWERCASE_EXTENSION
    call FIND_SUBSTRING
    test eax, eax
    jnz short .open_song
    mov eax, edi
    mov edx, UPPERCASE_EXTENSION
    call APPEND_EXTENSION
.open_song:
    push dword 0x100
    push dword 0x200
    push edi
    call OPEN_FILE
    add esp, 0xc
    mov esi, eax
    cmp eax, -1
    jnz short .read_song
    push edi
    push dword SONG_OPEN_ERROR
    call PRINT_ERROR
    add esp, 0x8
    jmp near EXIT_AFTER_OPEN_FAILURE
.read_song:
    ; Read the five channel tables, then the event count and packed events.
    mov eax, esi
    mov edx, CHANNEL_INSTRUMENTS
    mov ebx, 0x10
    call READ_FILE
    mov eax, esi
    mov edx, CHANNEL_TIMING_DIVISORS
    mov ebx, 0x10
    call READ_FILE
    mov eax, esi
    mov edx, CHANNEL_VOICE_COUNTS
    mov ebx, 0x10
    call READ_FILE
    mov eax, esi
    mov edx, CHANNEL_PARAMETERS
    mov ebx, 0x10
    call READ_FILE
    mov eax, esi
    mov edx, CHANNEL_LEVELS
    mov ebx, 0x10
    call READ_FILE
    mov eax, esi
    mov edx, EVENT_COUNT
    mov ebx, 0x2
    call READ_FILE
    movsx ebx, word [EVENT_COUNT]
    shl ebx, byte 0x2
    mov eax, esi
    mov edx, EVENT_TABLE
    call READ_FILE
    mov eax, esi
    call CLOSE_FILE
    cmp byte [RHYTHM_MODE], 0x0
    jnz short .check_rhythm_mode
    xor esi, esi
    mov [RHYTHM_CONTROL], si
    mov word [VOICE_COUNT], 0x9
    xor eax, eax
    mov ebx, 0xbd
    xor ecx, ecx
    write_opl
.check_rhythm_mode:
    cmp byte [RHYTHM_MODE], 0x1
    jnz near .done
    ; Program voices 6 through 8 for the five percussion channels.
    xor ecx, ecx
.copy_bass_drum_instrument:
    xor eax, eax
    mov al, [CHANNEL_INSTRUMENTS + 11]
    imul eax, eax, 0xb
    mov al, [ecx + eax + INSTRUMENT_TABLE]
    mov [esp + ecx + 0x100], al
    inc ecx
    cmp ecx, 0xb
    jl short .copy_bass_drum_instrument
    mov ah, [esp + 0x101]
    and ah, 0xc0
    mov al, [CHANNEL_LEVELS + 11]
    xor al, 0x3f
    or ah, al
    mov [esp + 0x101], ah
    push_instrument_parameters 0x100
    xor ecx, ecx
    mov cl, [esp + 0x125]
    xor ebx, ebx
    mov bl, [esp + 0x124]
    xor eax, eax
    mov edx, 0x6
    call write_voice_instrument
    xor ecx, ecx
.copy_snare_instrument:
    xor eax, eax
    mov al, [CHANNEL_INSTRUMENTS + 12]
    imul eax, eax, 0xb
    mov al, [ecx + eax + INSTRUMENT_TABLE]
    mov [esp + ecx + 0x100], al
    inc ecx
    cmp ecx, 0x5
    jl short .copy_snare_instrument
    mov ecx, 0x5
.copy_hi_hat_instrument:
    xor eax, eax
    mov al, [CHANNEL_INSTRUMENTS + 15]
    imul eax, eax, 0xb
    mov al, [ecx + eax + INSTRUMENT_TABLE]
    mov [esp + ecx + 0x100], al
    inc ecx
    cmp ecx, 0xb
    jl short .copy_hi_hat_instrument
    mov ah, [esp + 0x101]
    and ah, 0xc0
    mov al, [CHANNEL_LEVELS + 12]
    xor al, 0x3f
    or ah, al
    mov [esp + 0x101], ah
    mov al, [esp + 0x106]
    and al, 0xc0
    mov ah, [CHANNEL_LEVELS + 15]
    xor ah, 0x3f
    or al, ah
    mov [esp + 0x106], al
    push_instrument_parameters 0x100
    xor ecx, ecx
    mov cl, [esp + 0x125]
    xor ebx, ebx
    mov bl, [esp + 0x124]
    xor eax, eax
    mov edx, 0x7
    call write_voice_instrument
    xor ecx, ecx
.copy_tom_instrument:
    xor eax, eax
    mov al, [CHANNEL_INSTRUMENTS + 14]
    imul eax, eax, 0xb
    mov al, [ecx + eax + INSTRUMENT_TABLE]
    mov [esp + ecx + 0x100], al
    inc ecx
    cmp ecx, 0x5
    jl short .copy_tom_instrument
    mov ecx, 0x5
.copy_cymbal_instrument:
    xor eax, eax
    mov al, [CHANNEL_INSTRUMENTS + 13]
    imul eax, eax, 0xb
    mov al, [ecx + eax + INSTRUMENT_TABLE]
    mov [esp + ecx + 0x100], al
    inc ecx
    cmp ecx, 0xb
    jl short .copy_cymbal_instrument
    mov al, [esp + 0x101]
    and al, 0xc0
    mov ah, [CHANNEL_LEVELS + 14]
    xor ah, 0x3f
    or al, ah
    mov [esp + 0x101], al
    mov al, [esp + 0x106]
    and al, 0xc0
    mov ah, [CHANNEL_LEVELS + 13]
    xor ah, 0x3f
    or al, ah
    mov [esp + 0x106], al
    push_instrument_parameters 0x100
    xor ecx, ecx
    mov cl, [esp + 0x125]
    xor ebx, ebx
    mov bl, [esp + 0x124]
    xor eax, eax
    mov edx, 0x8
    call write_voice_instrument
    mov word [RHYTHM_CONTROL], 0x20
    mov word [VOICE_COUNT], 0x6
    xor eax, eax
    mov ebx, 0xbd
    mov ecx, 0x20
    write_opl
.done:
    xor eax, eax
    add esp, 0x10c
    jmp near LOAD_SONG_EPILOGUE

start_song:
    push ebx
    push ecx
    push edx
    push edi
    push ebp
    sub esp, 0x10
    cmp byte [MUSIC_ENABLED], 0x0
    jz near .done
    cmp dword [PLAYING], 0x1
    jz near .done
    xor ebx, ebx
    mov [esp + 0xc], ebx
    movsx eax, word [VOICE_COUNT]
    jmp short .check_voice_to_clear
.clear_voice:
    xor dl, dl
    mov [ecx + VOICE_CHANNEL], dl
    xor edi, edi
    mov [ecx * 4 + VOICE_STATE], edi
    lea ebp, [ecx + 0x1]
    mov [esp + 0xc], ebp
.check_voice_to_clear:
    mov ecx, [esp + 0xc]
    cmp eax, ecx
    jg short .clear_voice
    ; Assign the available melodic voices to channels.
    xor eax, eax
    mov [esp + 0xc], eax
.assign_channel:
    mov edx, [esp + 0xc]
    cmp byte [edx + CHANNEL_VOICE_COUNTS], 0x0
    jna short .next_channel
    movsx edx, word [VOICE_COUNT]
    cmp eax, edx
    jnl short .next_channel
    xor edx, edx
    mov ebx, [esp + 0xc]
    mov dl, [ebx + CHANNEL_VOICE_COUNTS]
.assign_voice:
    movsx ebx, word [VOICE_COUNT]
    cmp eax, ebx
    jnl short .next_channel
    test edx, edx
    jng short .next_channel
    mov bl, [esp + 0xc]
    mov [eax + VOICE_CHANNEL], bl
    dec edx
    inc eax
    jmp short .assign_voice
.next_channel:
    mov edx, [esp + 0xc]
    inc edx
    mov [esp + 0xc], edx
    cmp edx, 0x10
    jl short .assign_channel
    xor ecx, ecx
    mov [esp + 0xc], ecx
    jmp near .check_voice_to_program
.program_voice:
    xor eax, eax
.copy_instrument:
    xor edx, edx
    mov ebx, [esp + 0xc]
    mov dl, [ebx + VOICE_CHANNEL]
    xor ebx, ebx
    mov bl, [edx + CHANNEL_INSTRUMENTS]
    imul ebx, ebx, 0xb
    mov bl, [ebx + eax + INSTRUMENT_TABLE]
    mov [esp + eax], bl
    inc eax
    cmp eax, 0xb
    jl short .copy_instrument
    mov ah, 0x3f
    sub ah, [edx + CHANNEL_LEVELS]
    mov al, [esp + 0x1]
    and al, 0xc0
    or al, ah
    mov [esp + 0x1], al
    push_instrument_parameters 0x0
    xor ecx, ecx
    mov cl, [esp + 0x25]
    xor ebx, ebx
    mov bl, [esp + 0x24]
    xor eax, eax
    mov edx, [esp + 0x30]
    call write_voice_instrument
    mov eax, [esp + 0xc]
    xor cl, cl
    mov [eax + VOICE_NOTE], cl
    lea ebp, [eax + 0x1]
    mov [esp + 0xc], ebp
.check_voice_to_program:
    movsx eax, word [VOICE_COUNT]
    cmp eax, [esp + 0xc]
    jg near .program_voice
    ; Start one tick before the first event becomes due.
    mov eax, [EVENT_TABLE]
    shr eax, byte 0xc
    dec eax
    mov [MUSIC_TICK], eax
    mov [NEXT_EVENT_TICK], eax
    xor edx, edx
    mov [EVENT_INDEX], dx
    mov dword [PLAYING], 0x1
.done:
    xor eax, eax
    add esp, 0x10
    jmp near START_SONG_EPILOGUE

stop_song:
    push ebx
    push ecx
    push edx
    push esi
    cmp byte [MUSIC_ENABLED], 0x0
    jz short .done
    cmp dword [PLAYING], 0x0
    jz short .done
    xor esi, esi
    jmp short .check_voice
.silence_voice:
    ; Clear both frequency registers for each voice.
    lea ebx, [esi + 0xa0]
    xor eax, eax
    xor ecx, ecx
    write_opl
    lea ebx, [esi + 0xb0]
    xor eax, eax
    xor ecx, ecx
    write_opl
    inc esi
.check_voice:
    movsx ebx, word [VOICE_COUNT]
    cmp esi, ebx
    jl short .silence_voice
    xor ebx, ebx
    mov [PLAYING], ebx
.done:
    xor eax, eax
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

write_voice_instrument:
    push esi
    push edi
    push ebp
    sub esp, 0x8
    mov edi, edx
    mov [esp + 0x4], bl
    mov [esp], cl
    lea ebx, [edx + 0xa0]
    movzx esi, al
    mov eax, esi
    xor ecx, ecx
    write_opl
    lea ebx, [edi + 0xb0]
    mov eax, esi
    xor ecx, ecx
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x38]
    lea ebx, [edi + 0xc0]
    mov eax, esi
    write_opl
    movzx edi, byte [edi + OPERATOR_OFFSETS]
    xor ecx, ecx
    mov cl, [esp + 0x24]
    lea ebx, [edi + 0x20]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x28]
    lea ebx, [edi + 0x40]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x2c]
    lea ebx, [edi + 0x60]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x30]
    lea ebx, [edi + 0x80]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x34]
    lea ebx, [edi + 0xe0]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x4]
    lea ebx, [edi + 0x23]
    lea ebp, [edi + 0x43]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp]
    add edi, 0x3
    mov eax, esi
    mov ebx, ebp
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x18]
    lea ebx, [edi + 0x60]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x1c]
    lea ebx, [edi + 0x80]
    mov eax, esi
    write_opl
    xor ecx, ecx
    mov cl, [esp + 0x20]
    lea ebx, [edi + 0xe0]
    mov eax, esi
    write_opl
    add esp, 0x8
    pop ebp
    pop edi
    pop esi
    ret 0x24
