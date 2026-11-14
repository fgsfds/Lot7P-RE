bits 32
org START_OFFSET

%if CAMPAIGN
    call READ_SEED
    mov esi, eax
    mov [SETUP_TRIPLE + 2], ax
    movzx ecx, ax
    mov ebp, 9
    mov eax, ecx
    mov edx, ecx
    sar edx, 31
    idiv ebp
    add edx, byte 7
    mov [SETUP_TRIPLE], dx
    mov edx, ecx
    sar edx, 3
    mov ecx, 4
    mov eax, edx
    sar edx, 31
    idiv ecx
    add edx, byte 7
    mov [SETUP_TRIPLE + 4], dx
    mov ax, [SETUP_TRIPLE]
    shl eax, 6
    add esi, eax
    mov [SETUP_TRIPLE + 2], si
    movzx edx, si
    sar edx, 5
    mov ecx, 5
    mov eax, edx
    sar edx, 31
    idiv ecx
    add edx, byte 6
    mov [SETUP_TRIPLE + 2], dx


    ; Defaults applied after reading the setup file.
    %assign index 0
    %rep 12
        %if index = 0
            mov word [GAME_DEFAULTS], 100
        %elif index = 6
            mov word [GAME_DEFAULTS + index * 2], 1
        %else
            mov word [GAME_DEFAULTS + index * 2], 0
        %endif
        %assign index index + 1
    %endrep
    cmp byte [SETUP_BYTES + 4], 8
    jne short .default_mode
    movzx ax, byte [SETUP_BYTES + 5]
    cwde
    call APPLY_SETUP_MODE
    mov word [GAME_MODE], 6
    jmp short .initialize
.default_mode:
    mov word [GAME_MODE + 2], 0
    mov word [GAME_MODE], 1
    call DEFAULT_MODE
    jmp short .initialize
.missing_setup:
    mov eax, 5
    mov edx, 0xbc
    call RESOURCE_ERROR
.initialize:
    call PREPARE_CAMPAIGN
%endif
    call PREPARE_DISPLAY
%if RETAIL_BUILD || !CAMPAIGN
    mov eax, 0x13
    int 0x10
%endif
%if CAMPAIGN
    xor eax, eax
%else
    mov eax, 120
%endif
    call INITIALIZE_DISPLAY
%if CAMPAIGN
    xor eax, eax
.initialize_view:
    mov word [nosplit eax * 2 + VIEW_WIDTH], 320
    inc eax
    cmp eax, byte 2
    jl short .initialize_view
%endif
    mov eax, SOUND_PATH
    call LOAD_SOUND_PATH
    call INITIALIZE_WORLD
    call INITIALIZE_SESSION
%if CAMPAIGN
    mov word [GAME_MODE], 0
    movsx edx, word [GAME_MODE + 2]
    mov eax, edx
    movzx eax, byte [edx + eax * 4 + GAME_MODE + 0x22]
    mov edx, 1
    mov ebx, 1000
    call PLAY_INITIAL_SOUND
%else
    xor eax, eax
    call PREPARE_PROLOGUE
    mov word [GAME_MODE], 0
    jmp near NEXT_STATE
%endif
